{ config, pkgs, ... }:
{ networking.extraHosts = ''
127.0.0.1 claude.ai
127.0.0.1 chatgpt.com
127.0.0.1 deepseek.com
127.0.0.1 google.com
127.0.0.1 gemini.google.com
'';
}
