#!/bin/bash
# Git credential helper using gh auth token
gh auth token | sed 's/^/username=git\npassword=/'
