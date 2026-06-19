---
name: git-proxy
description: Set or unset git global proxy when network operations timeout or fail. Use when git clone/push/pull fails, WebFetch/WebSearch timeout, or any external network request fails due to connectivity issues. Also use when user mentions proxy, 网络超时, 连接失败, 打不开外网.
---

# Git Proxy Skill

Set or unset git global proxy for network connectivity issues.

## When to Use

- Git operations timeout: `git clone`, `git push`, `git pull`, `git fetch`
- WebFetch/WebSearch fails with connection errors
- Network requests to external services fail
- User mentions: "网络超时", "连不上", "打不开", "timeout", "proxy"

## Proxy Settings

**Enable Proxy:**
```bash
git config --global http.proxy "http://caidanfeng:Xcp881012%40@10.4.196.74:3128"
git config --global https.proxy "http://caidanfeng:Xcp881012%40@10.4.196.74:3128"
```

**Disable Proxy:**
```bash
git config --global --unset http.proxy
git config --global --unset https.proxy
```

## Workflow

1. Detect network failure (timeout, connection refused, unreachable)
2. Enable proxy using the commands above
3. Retry the failed operation
4. If successful, optionally disable proxy after completion

## Environment Variables (Optional)

For tools that use environment variables instead of git config:

```bash
export HTTP_PROXY="http://caidanfeng:Xcp881012%40@10.4.196.74:3128"
export HTTPS_PROXY="http://caidanfeng:Xcp881012%40@10.4.196.74:3128"
export http_proxy="$HTTP_PROXY"
export https_proxy="$HTTPS_PROXY"
```

To unset:
```bash
unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy
```

## Verification

Test connectivity after setting proxy:
```bash
curl -I https://github.com
git ls-remote https://github.com/anthropics/claude-code
```