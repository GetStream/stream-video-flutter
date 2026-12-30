"""Saves the pull requests of a repo to files, so they can be read in parts.

Usage: list-prs.py <owner/repo> <YYYY-MM-DD|open> <run_dir>

With a date, takes every PR created or merged since then; with `open`, every
open PR. Under <run_dir>/prs/<repo>/ it writes:

- index.txt    a few lines per PR: number, state, size, labels, title, files
- <N>.json     the PR with its body and complete file list
- <N>.diff     only for PRs over 100 files, where `gh pr diff` may refuse

Prints the path of index.txt and the number of PRs. Only reads from GitHub.
Fails rather than returning a cut-off list.
"""

import concurrent.futures
import datetime
import json
import pathlib
import re
import subprocess
import sys

# GitHub search returns no more than this many results.
LIMIT = 1000
# `gh pr list` returns no more than this many files per PR.
LISTED_FILES = 100
INDEX_FILES = 12
FIELDS = (
    "number,title,url,state,isDraft,mergedAt,createdAt,author,labels,body,"
    "baseRefName,headRefName,additions,deletions,changedFiles,files"
)


def gh(*args: str) -> str:
    return subprocess.run(
        ["gh", *args], check=True, stdout=subprocess.PIPE, text=True
    ).stdout


def list_prs(repo: str, *query: str) -> list:
    prs = json.loads(
        gh("pr", "list", "--repo", repo, *query, "--limit", str(LIMIT), "--json", FIELDS)
    )
    if len(prs) >= LIMIT:
        sys.exit(f"error: {LIMIT} or more PRs match; use a shorter window")
    return prs


def save(repo: str, pr: dict, out: pathlib.Path) -> None:
    pr["files"] = [file["path"] for file in pr["files"]]
    if pr["changedFiles"] > LISTED_FILES:
        lines = gh(
            "api", "--method", "GET", "--paginate",
            f"repos/{repo}/pulls/{pr['number']}/files?per_page=100",
            "--jq", ".[] | {filename, patch}",
        ).splitlines()
        files = [json.loads(line) for line in lines]
        pr["files"] = [file["filename"] for file in files]
        (out / f"{pr['number']}.diff").write_text(
            "".join(
                f"=== {file['filename']}\n{file['patch'] or '(no patch from GitHub)'}\n"
                for file in files
            )
        )
    (out / f"{pr['number']}.json").write_text(json.dumps(pr, indent=1))


def summary(pr: dict) -> str:
    state = pr["state"].lower()
    if pr["mergedAt"]:
        state += f" {pr['mergedAt'][:10]}"
    if pr["isDraft"]:
        state += ", draft"
    labels = ", ".join(label["name"] for label in pr["labels"])
    files = pr["files"][:INDEX_FILES]
    rest = pr["changedFiles"] - len(files)
    return "\n".join(
        [
            f"#{pr['number']} [{state}] +{pr['additions']} -{pr['deletions']}"
            f" ({labels}) {' '.join(pr['title'].split())}",
            *(f"  {file}" for file in files),
            *([f"  ... {rest} more"] if rest > 0 else []),
        ]
    )


def main(repo: str, since: str, run_dir: str) -> None:
    if not re.fullmatch(r"GetStream/[A-Za-z0-9][\w.-]*", repo):
        sys.exit(f"error: not a GetStream repo: {repo}")
    if since == "open":
        queries = [("--state", "open")]
    else:
        since = datetime.date.fromisoformat(since).isoformat()
        queries = [
            ("--state", "all", "--search", f"created:>={since}"),
            ("--state", "merged", "--search", f"merged:>={since}"),
        ]
    out = pathlib.Path(run_dir) / "prs" / repo.split("/")[1]
    out.mkdir(parents=True, exist_ok=True)

    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        lists = pool.map(lambda query: list_prs(repo, *query), queries)
        prs = {pr["number"]: pr for found in lists for pr in found}
        ordered = [prs[number] for number in sorted(prs, reverse=True)]
        list(pool.map(lambda pr: save(repo, pr, out), ordered))

    index = out / "index.txt"
    index.write_text("".join(summary(pr) + "\n" for pr in ordered))
    print(f"index={index}")
    print(f"count={len(ordered)}")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit("usage: list-prs.py <owner/repo> <YYYY-MM-DD|open> <run_dir>")
    try:
        main(*sys.argv[1:])
    except (ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"error: {error}")
