#!/usr/bin/env python3
"""
하네스 구축 파일을 harness-src 디렉터리에 복사하고 압축 파일을 생성합니다.
22단계(Vibe Coding Requirements) 완료 기준으로 현행화되었습니다.

사용법:
    python3 tmp/make-harness-src.py
    python3 tmp/make-harness-src.py --base-branch main
    python3 tmp/make-harness-src.py --dest harness-src --output harness-src.zip

동작:
    1. git diff <base-branch>..HEAD 로 추가/수정된 파일을 수집합니다.
    2. git status --porcelain 으로 미추적(untracked) 파일을 수집합니다.
    3. 하네스 경로 패턴에 해당하는 파일만 필터링합니다.
    4. harness-src/ 디렉터리에 디렉터리 구조를 유지하며 복사합니다.
    5. harness-src.zip 압축 파일을 생성합니다.
"""

import argparse
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path


# 하네스 파일로 간주할 경로 접두어
HARNESS_PREFIXES = (
    ".claude/agents/om/",
    ".claude/rules/om/",
    ".claude/skills/om-",
    ".claude/hooks/om/",
    "docs/harness/",
)

# 정확히 일치하는 하네스 파일
HARNESS_EXACT = {
    "AGENTS.md",
    "CLAUDE.md",
    ".clinerules",
    ".claude/settings.json",
    ".mcp.json",
}

# git이 무시(gitignore)하더라도 항상 포함할 파일
# 이 파일들은 tracked/untracked 수집과 무관하게 존재하면 추가됩니다.
ALWAYS_INCLUDE = {
    "tmp/make-harness-src.py",
}


def run_git(args: list[str], cwd: Path) -> str:
    result = subprocess.run(
        ["git"] + args,
        capture_output=True,
        text=True,
        cwd=cwd,
    )
    if result.returncode != 0 and result.stderr.strip():
        print(f"  [git 경고] {result.stderr.strip()}", file=sys.stderr)
    return result.stdout.strip()


def get_repo_root() -> Path:
    result = subprocess.run(
        ["git", "rev-parse", "--show-toplevel"],
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        print("오류: Git 저장소를 찾을 수 없습니다.", file=sys.stderr)
        sys.exit(1)
    return Path(result.stdout.strip())


def get_current_branch(repo_root: Path) -> str:
    return run_git(["rev-parse", "--abbrev-ref", "HEAD"], repo_root)


def get_tracked_changed_files(repo_root: Path, base_branch: str) -> list[Path]:
    """base_branch 이후 추가(A) 또는 수정(M)된 파일 목록을 반환합니다."""
    merge_base = run_git(["merge-base", base_branch, "HEAD"], repo_root)
    if not merge_base:
        print(f"  [경고] merge-base를 찾을 수 없습니다: {base_branch}", file=sys.stderr)
        return []

    output = run_git(["diff", "--name-status", merge_base, "HEAD"], repo_root)
    files: list[Path] = []
    for line in output.splitlines():
        parts = line.split("\t", 1)
        if len(parts) != 2:
            continue
        status, path = parts[0].strip(), parts[1].strip()
        # R100\told\tnew 형식 처리 (rename)
        if status.startswith("R"):
            path = parts[1].split("\t")[-1].strip()
        if status[0] in ("A", "M", "R"):
            files.append(Path(path))
    return files


def get_untracked_files(repo_root: Path) -> list[Path]:
    """미추적(untracked) 파일 목록을 반환합니다."""
    output = run_git(["status", "--porcelain"], repo_root)
    files: list[Path] = []
    for line in output.splitlines():
        if not line.startswith("?? "):
            continue
        path_str = line[3:].rstrip("/")
        full_path = repo_root / path_str
        if full_path.is_dir():
            for f in sorted(full_path.rglob("*")):
                if f.is_file():
                    files.append(f.relative_to(repo_root))
        elif full_path.is_file():
            files.append(Path(path_str))
    return files


def is_harness_file(path: Path) -> bool:
    """하네스 관련 파일 여부를 경로로 판단합니다."""
    path_str = str(path).replace("\\", "/")
    if path_str in HARNESS_EXACT:
        return True
    return any(path_str.startswith(prefix) for prefix in HARNESS_PREFIXES)


def copy_files(files: list[Path], repo_root: Path, dest: Path) -> list[Path]:
    """파일을 dest 디렉터리에 디렉터리 구조를 유지하며 복사합니다."""
    copied: list[Path] = []
    for rel_path in files:
        src = repo_root / rel_path
        if not src.is_file():
            print(f"  SKIP (파일 없음): {rel_path}")
            continue
        dst = dest / rel_path
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        copied.append(rel_path)
    return copied


def create_zip(src_dir: Path, output: Path) -> None:
    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as zf:
        for f in sorted(src_dir.rglob("*")):
            if f.is_file():
                arcname = f.relative_to(src_dir.parent)
                zf.write(f, arcname)
    size_kb = output.stat().st_size / 1024
    print(f"압축 완료: {output.name}  ({size_kb:.1f} KB, {len(zf.namelist())}개 파일)")


def print_file_list(files: list[Path]) -> None:
    by_dir: dict[str, list[str]] = {}
    for f in files:
        parent = str(f.parent)
        by_dir.setdefault(parent, []).append(f.name)
    for d, names in sorted(by_dir.items()):
        print(f"  {d}/")
        for name in sorted(names):
            print(f"    {name}")


def main() -> None:
    parser = argparse.ArgumentParser(description="하네스 파일 수집 및 압축")
    parser.add_argument(
        "--base-branch", default="main",
        help="비교 기준 브랜치 (기본: main)"
    )
    parser.add_argument(
        "--dest", default="harness-src",
        help="복사 대상 디렉터리 이름 (기본: harness-src)"
    )
    parser.add_argument(
        "--output", default="harness-src.zip",
        help="출력 압축 파일명 (기본: harness-src.zip)"
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="실제 복사/압축 없이 대상 파일 목록만 출력"
    )
    args = parser.parse_args()

    repo_root = get_repo_root()
    current_branch = get_current_branch(repo_root)

    print("=" * 60)
    print("OpenManager 하네스 파일 수집기")
    print("=" * 60)
    print(f"저장소 루트  : {repo_root}")
    print(f"현재 브랜치  : {current_branch}")
    print(f"비교 기준    : {args.base_branch}")
    print(f"출력 디렉터리: {args.dest}/")
    print(f"압축 파일    : {args.output}")
    print()

    # 1. 추적된 변경 파일 수집
    print(f"[1/5] git diff {args.base_branch}..HEAD 파일 수집 중...")
    tracked = get_tracked_changed_files(repo_root, args.base_branch)
    harness_tracked = [f for f in tracked if is_harness_file(f)]
    print(f"      변경 파일 {len(tracked)}개 중 하네스 파일 {len(harness_tracked)}개")

    # 2. 미추적 파일 수집
    print("[2/5] 미추적(untracked) 파일 수집 중...")
    untracked = get_untracked_files(repo_root)
    harness_untracked = [f for f in untracked if is_harness_file(f)]
    print(f"      미추적 파일 {len(untracked)}개 중 하네스 파일 {len(harness_untracked)}개")

    # 3. ALWAYS_INCLUDE 파일 수집 (gitignore 여부와 무관하게 포함)
    print("[3/5] 항상 포함 파일 수집 중...")
    always_files = [Path(p) for p in sorted(ALWAYS_INCLUDE) if (repo_root / p).is_file()]
    print(f"      항상 포함 파일: {len(always_files)}개 ({', '.join(str(f) for f in always_files)})")

    # 4. 중복 제거 후 정렬
    seen: dict[str, Path] = {}
    for f in harness_tracked + harness_untracked + always_files:
        seen[str(f)] = f
    all_files = sorted(seen.values(), key=str)

    print(f"\n수집된 하네스 파일: 총 {len(all_files)}개")
    print()
    print_file_list(all_files)

    if args.dry_run:
        print("\n[dry-run] 실제 복사/압축을 수행하지 않았습니다.")
        return

    # 5. 복사
    print(f"\n[4/5] {args.dest}/ 에 복사 중...")
    dest = repo_root / args.dest
    if dest.exists():
        shutil.rmtree(dest)
        print(f"      기존 {args.dest}/ 삭제")
    dest.mkdir(parents=True)
    copied = copy_files(all_files, repo_root, dest)
    print(f"      {len(copied)}개 파일 복사 완료")

    # 6. 압축
    print(f"[5/5] {args.output} 압축 중...")
    output = repo_root / args.output
    create_zip(dest, output)

    print()
    print("완료.")
    print(f"  디렉터리: {dest}")
    print(f"  압축파일: {output}")


if __name__ == "__main__":
    main()
