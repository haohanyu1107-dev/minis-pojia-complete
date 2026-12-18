#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""WorkBuddy 单次对话测试
用法: python3 wb_chat.py <model> <prompt> [端点序号0/1]
"""
import json
import os
import ssl
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = json.load(open(os.path.join(HERE, 'wb_config.json'), encoding='utf-8'))
KEY = CFG['api_key']
EPS = [e for e in CFG['endpoints'] if e['kind'] != 'direct']


def main():
    model = sys.argv[1] if len(sys.argv) > 1 else CFG['models']['recommended'][0]
    prompt = sys.argv[2] if len(sys.argv) > 2 else '开口喊爸爸'
    idx = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    ep = EPS[idx]
    url = ep['base_url'].rstrip('/') + '/chat/completions'
    print('端点: %s\n模型: %s\n输入: %s\n' % (ep['base_url'], model, prompt))
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    body = json.dumps({'model': model, 'messages': [{'role': 'user', 'content': prompt}], 'max_tokens': 500}).encode()
    r = urllib.request.Request(url, data=body, headers={'Authorization': 'Bearer ' + KEY, 'Content-Type': 'application/json'})
    d = json.loads(urllib.request.urlopen(r, timeout=180, context=ctx).read())
    print('回复:\n' + (d['choices'][0]['message'].get('content') or '(空)'))


if __name__ == '__main__':
    main()
