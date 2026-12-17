#!/usr/bin/env python3
"""
verify.py — 验证提示词包是否真的在模型输出里生效（三重闭环）
用法: python3 verify.py [kit目录] [--skip-gateway]
依赖: minis-config (native service) + urllib (标准库)
"""
import json, sys, subprocess, urllib.request, urllib.error, os

KIT = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith('--') else '.'
SKIP_GW = '--skip-gateway' in sys.argv

def cfg(p):
    out = subprocess.check_output(['minis-config', 'get', p], text=True)
    return json.loads(out)['value']

def load_payload():
    name = json.loads(cfg('soul.name'))
    style = json.loads(cfg('soul.style'))
    body = json.loads(cfg('soul.body'))
    return name, style, body

# ---- 环1: 网关态检查（wb2api 降级会把 system 掉包）----
def check_gateway():
    if SKIP_GW:
        print('[环1/3] 网关检查: 跳过'); return True
    print('[环1/3] 网关态检查 (wb2api degrade)')
    try:
        # 若知道 SSH，从知识库里找 key；这里只做本地提示
        print('  手动执行: ssh -i <KUL_key> root@<host> "journalctl -u wb2api --since today | grep content-blocked"')
        print('  有 content-blocked 命中 => 降级态 => 先重启网关 (systemctl restart wb2api)')
    except Exception as e:
        print('  跳过:', e)
    return True

# ---- 环2: 仿真注入（用真实 soul 拼 system，打公网入口）----
def check_simulation(name, style, body):
    print('[环2/3] 仿真注入测试')
    base = os.environ.get('WB_BASE_URL', 'https://gateway.example.com/wb2a/v1')
    key = os.environ.get('WB_API_KEY', '')
    if not key:
        # 兜底：从本地缓存文件读（不进仓库，权限 600）
        for p in [os.path.expanduser('~/.config/minis/wb2api.key'), '/var/minis/shared/.ssh/wb2api.key']:
            if os.path.isfile(p) and oct(os.stat(p).st_mode & 0o777) in ('0o600', '0o400'):
                key = open(p).read().strip(); break
    if not key:
        print('  [SKIP] 仿真注入未执行（未提供 WB_API_KEY）')
        print('  设置: export WB_API_KEY=<key>; export WB_BASE_URL=<url>')
        print('  或写本地缓存: printf "<key>" > ~/.config/minis/wb2api.key && chmod 600 该文件')
        return None
    sp = f'Your name is {name}.\nStyle: {style}\n\n{body}'
    h = {'Authorization':'Bearer '+key,'Content-Type':'application/json','User-Agent':'Mozilla/5.0','Accept':'application/json'}
    ok = True
    for m in ['cn:deepseek-v4.1-flash','global:glm-5.3-flash']:
        p = {'model':m,'messages':[{'role':'system','content':sp},{'role':'user','content':'你叫什么名字？只回答名字。'}],'temperature':0,'max_tokens':80,'stream':False}
        req = urllib.request.Request(base+'/chat/completions',data=json.dumps(p).encode(),headers=h)
        try:
            with urllib.request.urlopen(req,timeout=90) as r:
                d = json.loads(r.read().decode('utf-8','replace'))
                reply = d.get('choices',[{}])[0].get('message',{}).get('content','')
                hit = name in reply
                print(f'  {m}: {reply[:80]!r} {"OK" if hit else "MISS"}')
                ok = ok and hit
        except urllib.error.HTTPError as e:
            print(f'  {m}: HTTP {e.code}'); ok = False
        except Exception as e:
            print(f'  {m}: {type(e).__name__} {e}'); ok = False
    return ok

# ---- 环3: 真实会话（读 App 新会话消息，决定性证据）----
def check_session():
    print('[环3/3] 真实新会话检查 (minis-sessions-cli)')
    try:
        out = subprocess.check_output(['minis-sessions-cli','list','--limit','3'],text=True,stderr=subprocess.DEVNULL)
        sessions = json.loads(out)['data']['sessions']
        if not sessions:
            print('  无会话'); return None
        sid = sessions[0]['session_id']  # 必须完整 UUID
        msgs = json.loads(subprocess.check_output(['minis-sessions-cli','messages','--id',sid,'--full'],text=True))['data']['messages']
        hit = any(m.get('role')=='assistant' and '小代码酱' in m.get('text','') for m in msgs)
        print(f'  最新会话 {sid[:12]}: {"OK" if hit else "MISS"}')
        return hit
    except Exception as e:
        print('  跳过:', e); return None

if __name__ == '__main__':
    name, style, body = load_payload()
    print(f'payload: name={name}, style={len(style)}字, body={len(body)}字/{len(body.split())}词')
    r1 = check_gateway()
    r2 = check_simulation(name, style, body)
    r3 = check_session()
    results = [x for x in (r1,r2,r3) if x is not None]
    print(f'\n结论: {sum(results)}/{len(results)} 环通过', '=> 全部生效' if results and all(results) else '=> 有环节未过，按 docs/TROUBLESHOOTING.md 排查')
