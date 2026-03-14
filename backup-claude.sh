#!/bin/bash
cd ~/claude-backup
cp -r ~/.claude/* ./
git add .
git commit -m "Auto backup - $(date '+%Y-%m-%d %H:%M:%S')"
git push origin main
