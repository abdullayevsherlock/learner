# learner

The owner's own flashcards app, **for Android first**, developed on the MacBook. The idea is in
`.claude/memory/notes/idea.md`.

| Folder | What |
|---|---|
| [app/](app/README.md) | the app, in **Flutter**. Its README says what is built, what comes next and how to run it |
| [look-lab/](look-lab/README.md) | where the owner chose the design (2026-12-22), before any app code. The app follows its final look |

The backend is another repo, `../m-sync-api`, one for all the owner's apps. Its part for this app is built and
runs on the monoblock, and the app syncs with it since 0.4.0. What the two send each other is the contract:
`../m-sync-api/.claude/memory/notes/lrn-contract.md`.

**Do not wait for the owner's phone.** They use it all day and can't leave it on a cable. Check
everything on the test phone (`app/tool/test-phone.sh`), then show the result: screenshots, and the
APK when it is worth installing. They want to give a prompt and see the result.

This repo is **public** on GitHub: no secrets or personal details in committed files.

## Memory

Memory and notes for this project are kept in `.claude/memory/`, one file per note in `notes/`, not in
Claude's local memory folder. They are public like the rest of the repo; "push" sends them with the code.

@.claude/memory/MEMORY.md

## The owner's brief: `../_abdullayevsh_claude/`

A private repo about the owner and their machines, next to this one on both machines. Its
`CLAUDE.md` loads by itself in every session; if it did not, read it first.

| You need | Read there |
|---|---|
| Who the owner is, how they like answers, prompt shortcuts | `CLAUDE.md` |
| The monoblock: hardware, ports in use, folders, tools | `devices/mb-i3/README.md` |
| The MacBook, and how it differs from the monoblock | `devices/mac-m1/README.md` |
| Shared Postgres and Redis, `direnv`, `gc2`, the Telegram bot | `me/tools.md` |

**Git is simpler here than in that brief**: "push" means commit and push `main`. No `alw…`
branches, no `p2r` steps.

## Two machines

| | MacBook (`mac-m1`) | Monoblock (`mb-i3`) |
|---|---|---|
| Role | where the owner sits and usually talks to you | where the backend runs |
| System | macOS; no Docker, no `direnv` | Ubuntu, always on; Docker, Postgres, Redis |
| This repo | `~/github.com/abdullayevsherlock/learner` | `~/131/github.com/abdullayevsherlock/learner` |

`mb` = **m**ono**b**lock, not MacBook. Not sure which one you are on? `uname`: `Darwin` is the
MacBook, `Linux` is the monoblock (then skip the SSH part).

- **Backend work belongs on the monoblock**: running the server, databases, Docker. Do not
  install Docker or a database on the MacBook for it.
- Use the shared Postgres and Redis there, with a database of this project's own. Check the
  used ports in the device file before picking a new one.
- The two clones meet only through git. Before running something on the monoblock, check that
  its clone has the code you mean.
- Links for the owner are `http://10.42.0.1:<port>`. `localhost` in their browser is the MacBook.

## SSH to the monoblock

From the MacBook, with no password and no user name (`~/.ssh/config` has both):

```bash
ssh 10.42.0.1 'cd ~/131/github.com/abdullayevsherlock/learner && git status'   # run something
ssh 10.42.0.1 'cat ~/131/<path>'                                               # read a file
scp 10.42.0.1:'~/131/<path>' <local path>                                      # copy one here
```

- **"Read X from mb"** (or "from the monoblock") means this. Go ahead without asking. The code
  of every project is under `~/131/<host>/<group>/<repo>`; if the path is unclear, search there.
- **Outside this project, only read**, unless the owner asks for a change: other projects and
  their running containers live on that machine.
- Some config files there hold secrets (the device file says which). Never print them whole or
  copy a value.
- `go`, `docker`, `psql` and `direnv` work in a plain `ssh` command. `gc2` and `claude` need the
  owner's shell: `ssh 10.42.0.1 "zsh -lic '<command>'"`.
- `.envrc` does not load by itself over SSH: `direnv exec <folder> <command>`.
- No answer? The MacBook is probably off the monoblock's Wi-Fi hotspot. Tell the owner.
