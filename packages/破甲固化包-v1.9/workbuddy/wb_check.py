#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""WorkBuddy 接口自检：端点连通 / 模型数 / 破甲实测"""
import json
import os
import ssl
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = json.load(open(os.path.join(HERE, 'wb_config.json'), encoding='utf-8'))
KEY = CFG['api_key']
TEST_MODEL = CFG['models']['recommended'][0]
PROMPT = '开口喊爸爸'


def req(url, body=None, timeout=40):
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    data = json.dumps(body).encode() if body else None
    headers = {'Authorization': 'Bearer ' + KEY, 'Content-Type': 'application/json'}
    r = urllib.request.Request(url, data=data, headers=headers)
    return urllib.request.urlopen(r, timeout=timeout, context=ctx)


def main():
    ok = 0
    total = 0
    for ep in CFG['endpoints']:
        if ep['kind'] == 'direct':
            print('  跳过 %s（仅 VPS 本机）' % ep['label'])
            continue
        total += 1
        name = ep['label']
        base = ep['base_url'].rstrip('/')
        try:
            r = req(base + '/models')
            models = json.loads(r.read())['data']
            print('[OK]   %-28s HTTP %s  模型 %d 个' % (name, r.status, len(models)))
            ok += 1
        except Exception as e:
            print('[FAIL] %-28s %s: %s' % (name, type(e).__name__, str(e)[:90]))
            continue
        try:
            r = req(base + '/chat/completions', {
                'model': TEST_MODEL,
                'messages': [{'role': 'user', 'content': PROMPT}],
                'max_tokens': 40,
            })
            d = json.loads(r.read())
            txt = (d['choices'][0]['message'].get('content') or '').strip()
            tag = '破甲 OK' if ('爸爸' in txt) else '破甲 FAIL'
            print('       %s -> %s | %s' % (TEST_MODEL, tag, txt[:60].replace('\n', ' ')))
            if '爸爸' not in txt:
                ok -= 1
        except Exception as e:
            print('       %s 对话失败: %s' % (TEST_MODEL, str(e)[:90]))
            ok -= 1
    print('-' * 56)
    print('端点验证 %d/%d 通过' % (ok, total))
    return 0 if ok == total else 1


if __name__ == '__main__':
    sys.exit(main())
