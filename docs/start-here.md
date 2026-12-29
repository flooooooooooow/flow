# Terminal help

<!-- Retained fragment URLs for earlier editions. -->
<a id="start-here"></a>
<a id="1-open-a-terminal"></a>
<a id="2-install-the-build-tools"></a>
<a id="3-install-flow"></a>
<a id="4-clear-an-old-setting"></a>
<a id="5-run-your-first-program"></a>
<a id="6-run-something-that-moves"></a>
<a id="7-let-an-ai-write-flow-for-you"></a>
<a id="using-a-different-assistant"></a>
<a id="8-make-a-picture"></a>
<a id="where-to-go-next"></a>

Use this page if opening a terminal or creating a source file is new to you.
Installation and the first program are in [Install and run Flow](getting-started.md).

## Open a terminal

On macOS, open your terminal application from Applications or Spotlight.
On Linux, open the terminal application from your desktop's application menu.

Type a command and press Return to run it. Commands beginning with `cd` change
the folder in which subsequent commands run.

## Choose a working folder

If you installed Flow from source, stay in the cloned `flow` folder and use
`./flow` in commands. The leading `./` means the executable in this folder.

If you installed the `flow` command on your path, you can work in another folder:

```bash
mkdir -p ~/flow-play
cd ~/flow-play
```

## Create a source file

Open a plain-text editor, paste the program from
[Hello, Flow](getting-started.md#2-hello-flow), and save it as `hello.flow`
in your working folder. Check that the editor has kept the `.flow` extension.

Run the command shown in that guide from the same folder. The program prints
`Hello, Flow!`. Other compiler messages can vary with your installation.

## When something goes wrong

Use the [installation troubleshooting section](getting-started.md#troubleshooting)
for missing commands, build tools, and old compiler settings.
For a program error, read the first diagnostic and its source location.

## Continue

[The Flow Book](book/README.md) starts with a complete program and explains
each part. The [exercise map](tutorials/README.md) provides practice alongside
the chapters. [Build with Flow](guides/README.md) groups guides by task.
