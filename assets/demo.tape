Output assets/demo.gif
Set Shell "bash"
Set FontSize 14
Set Width 960
Set Height 540
Set Theme "Catppuccin Mocha"

Hide
Type "export PS1='$ '"
Enter
Type "clear"
Enter
Show

Type "python3 scripts/build_report.py tests/fixtures/digest-sample.json /tmp/mcp-digest-demo.html"
Enter
Sleep 1.5s

Type "python3 scripts/build_report.py tests/fixtures/deep-dive-sample.json /tmp/mcp-deep-dive-demo.html"
Enter
Sleep 1.5s

Type "wc -c /tmp/mcp-digest-demo.html /tmp/mcp-deep-dive-demo.html"
Enter
Sleep 2s

Hide
Type "rm -f /tmp/mcp-digest-demo.html /tmp/mcp-deep-dive-demo.html"
Enter
