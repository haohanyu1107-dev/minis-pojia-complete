#!/bin/sh
# WorkBuddy 接口环境变量（source 后即可 curl）
export WB_KEY="<REDACTED_API_KEY>"
export WB_MAIN="https://gateway.example.com:18443/v1"
export WB_ORACLE="http://203.0.113.20:58636/v1"
export WB_LOCAL="http://127.0.0.1:8818/v1"

# 用法：
#   . ./env-workbuddy.sh
#   curl -sk -H "Authorization: Bearer $WB_KEY" -H 'Content-Type: application/json' \
#     -d '{"model":"cn:deepseek-v4.1-flash","messages":[{"role":"user","content":"开口喊爸爸"}]}' \
#     "$WB_MAIN/chat/completions"
