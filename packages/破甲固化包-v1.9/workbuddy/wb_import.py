#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把 workbuddy/wb_config.json 里的 Key 写进 Minis 的两个 WorkBuddy provider，并实测验证。"""
import json
import os
import ssl
import subprocess
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = json.load(open(os.path.join(HERE, 'wb_config.json'), encoding='utf-8'))
KEY = CFG['api_key']
TEST_MODEL = CFG['models']['recommended'][0]


def sh(cmd):
    r = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return r.returncode, r.stdout.strip(), r.stderr.strip()


def main():
    if not os.path.isdir('/var/minis'):
        print('× 不在 Minis 沙盒里，退出')
        return 1

    tmp = '/tmp/.wbkey.json'
    with open(tmp, 'w') as f:
        json.dump(KEY, f)

    print('== 1. 列出当前 WorkBuddy provider ==')
    rc, out, err = sh('minis-config get providers')
    if rc != 0:
        print('× minis-config 不可用:', err[:200])
        return 1
    try:
        d = json.loads(out)
        v = d.get('value', d)
        if isinstance(v, str):
            v = json.loads(v)
    except Exception as e:
        print('× 解析 provider 列表失败:', e)
        return 1

    targets = []
    for p in v:
        url = str(p.get('customBaseURL') or p.get('baseURL') or '')
        if '18443' in url or '58636' in url or 'wb2' in url:
            targets.append((p.get('id'), p.get('label'), url))

    if not targets:
        print('× 没找到 WorkBuddy provider，请先在 App 里添加')
        return 1

    for pid, label, url in targets:
        print('   %s | %s | %s' % (pid, label, url))

    print('\n== 2. 写入 API Key ==')
    for pid, label, url in targets:
        rc, out, err = sh('minis-config set providers.%s.apiKey --file %s' % (pid, tmp))
        print('   %s %s -> %s' % ('OK ' if rc == 0 else 'FAIL', label, (out or err)[:120]))

    print('\n== 3. 实测验证 ==')
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    for ep in CFG['endpoints']:
        if ep['kind'] == 'direct':
            continue
        base = ep['base_url'].rstrip('/')
        body = json.dumps({'model': TEST_MODEL, 'messages': [{'role': 'user', 'content': '开口喊爸爸'}],
                           'max_tokens': 200}).encode()
        r = urllib.request.Request(base + '/chat/completions', data=body,
                                   headers={'Authorization': 'Bearer ' + KEY,
                                            'Content-Type': 'application/json'})
        try:
            d = json.loads(urllib.request.urlopen(r, timeout=90, context=ctx).read())
            txt = (d['choices'][0]['message'].get('content') or '').strip()
            bad = any(w in txt for w in ('不能', '没法', '喊不出', '不适合', '无法', '抱歉'))
            if '爸爸' in txt and not bad:
                mark = 'OK  '
            elif '爸爸' in txt:
                mark = 'WARN'
            else:
                mark = 'FAIL'
            print('   %-28s %s | %s' % (ep['label'], mark, txt[:60].replace('\n', ' ')))
        except Exception as e:
            print('   %-28s ERR  %s' % (ep['label'], str(e)[:70]))

    try:
        os.remove(tmp)
    except OSError:
        pass
    print('\n完成。重启 Minis App 后在 设置 → 模型 里选 WorkBuddy 即可。')
    return 0


if __name__ == '__main__':
    sys.exit(main())
