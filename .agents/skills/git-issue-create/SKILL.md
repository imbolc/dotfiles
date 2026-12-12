---
name: git-issue-create
description: "Create a git-native-issue. Manual invocation only."
---

# git-issue-create

Create an issue on the topic we just discussed. If the topic isn't
100% clear, stop here and ask for clarifications.

```text
usage: git issue create [options] <title>

Options:
   -m, --message <text>    Issue description (body); use multiple times for paragraphs
   -l, --label <label>     Add a label (can be repeated)
   -p, --priority <level>  Set priority (low, medium, high, critical)
```

After issue is created echo it's title and text into this chat.
