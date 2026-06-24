from __future__ import annotations

import json
from collections.abc import Iterator
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import cv2


DATASET_ROOT = Path(__file__).resolve().parent
RAW_ROOT = DATASET_ROOT / "raw"
REPORT_JSON = DATASET_ROOT / "dataset_report.json"
REPORT_MD = DATASET_ROOT / "dataset_report.md"

CLASS_FOLDERS = {
    "dry": "Dry Soil",
    "moderate": "Moderate Soil",
    "wet": "Wet Soil",
}
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}


def main() -> None:
    ensure_dataset_folders()
    report = inspect_dataset()
    write_json_report(report)
    write_markdown_report(report)
    print_summary(report)


def ensure_dataset_folders() -> None:
    for class_name in CLASS_FOLDERS:
        (RAW_ROOT / class_name).mkdir(parents=True, exist_ok=True)


def inspect_dataset() -> dict[str, Any]:
    classes: dict[str, Any] = {}
    unsupported_files: list[str] = []
    unreadable_files: list[str] = []

    for class_name, label in CLASS_FOLDERS.items():
        class_dir = RAW_ROOT / class_name
        total_files = 0
        supported_count = 0
        readable_count = 0
        unreadable_count = 0
        unsupported_count = 0

        for file_path in iter_visible_files(class_dir):
            total_files += 1
            relative_path = str(file_path.relative_to(DATASET_ROOT))
            if file_path.suffix.lower() not in SUPPORTED_EXTENSIONS:
                unsupported_count += 1
                unsupported_files.append(relative_path)
                continue

            supported_count += 1
            image = cv2.imread(str(file_path))
            if image is None or image.size == 0:
                unreadable_count += 1
                unreadable_files.append(relative_path)
                if image is not None:
                    del image
                continue

            readable_count += 1
            del image

        classes[class_name] = {
            "label": label,
            "total_files": total_files,
            "supported_images": supported_count,
            "readable_images": readable_count,
            "unreadable_images": unreadable_count,
            "unsupported_files": unsupported_count,
        }

    total_files = sum(item["total_files"] for item in classes.values())
    total_supported = sum(item["supported_images"] for item in classes.values())
    total_readable = sum(item["readable_images"] for item in classes.values())
    total_unreadable = sum(item["unreadable_images"] for item in classes.values())
    total_unsupported = sum(item["unsupported_files"] for item in classes.values())

    return {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "dataset_root": str(DATASET_ROOT),
        "supported_extensions": sorted(SUPPORTED_EXTENSIONS),
        "summary": {
            "total_files": total_files,
            "total_supported_images": total_supported,
            "total_readable_images": total_readable,
            "total_unreadable_images": total_unreadable,
            "total_unsupported_files": total_unsupported,
        },
        "classes": classes,
        "unreadable_files": unreadable_files,
        "unsupported_files": unsupported_files,
    }


def iter_visible_files(root: Path) -> Iterator[Path]:
    for path in root.rglob("*"):
        if path.is_file() and not path.name.startswith("."):
            yield path


def write_json_report(report: dict[str, Any]) -> None:
    REPORT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")


def write_markdown_report(report: dict[str, Any]) -> None:
    lines = [
        "# Dataset Inspection Report",
        "",
        f"Generated: {report['generated_at']}",
        "",
        "## Class Distribution",
        "",
        "| Class | Label | Total Files | Supported Images | Readable Images | Distribution | Unreadable Images | Unsupported Files |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]

    total_readable = report["summary"]["total_readable_images"]
    for class_name, info in report["classes"].items():
        distribution = (
            f"{(info['readable_images'] / total_readable) * 100:.1f}%"
            if total_readable
            else "0.0%"
        )
        lines.append(
            f"| {class_name} | {info['label']} | {info['total_files']} | "
            f"{info['supported_images']} | {info['readable_images']} | {distribution} | "
            f"{info['unreadable_images']} | {info['unsupported_files']} |"
        )

    lines.extend(
        [
            "",
            "## Summary",
            "",
            f"- Total files checked: {report['summary']['total_files']}",
            f"- Total supported images: {report['summary']['total_supported_images']}",
            f"- Total readable images: {report['summary']['total_readable_images']}",
            f"- Total unreadable images: {report['summary']['total_unreadable_images']}",
            f"- Total unsupported files: {report['summary']['total_unsupported_files']}",
            f"- Supported formats: {', '.join(report['supported_extensions'])}",
            "",
            "## Unreadable Files",
            "",
        ]
    )

    lines.extend(format_file_list(report["unreadable_files"]))
    lines.extend(["", "## Unsupported Files", ""])
    lines.extend(format_file_list(report["unsupported_files"]))

    REPORT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")


def format_file_list(files: list[str]) -> list[str]:
    if not files:
        return ["- None"]
    return [f"- `{file_path}`" for file_path in files]


def print_summary(report: dict[str, Any]) -> None:
    print("Dataset inspection complete.")
    print(f"Files checked: {report['summary']['total_files']}")
    print(f"Supported images: {report['summary']['total_supported_images']}")
    print(f"Readable images: {report['summary']['total_readable_images']}")
    print(f"Unreadable images: {report['summary']['total_unreadable_images']}")
    print(f"Unsupported files: {report['summary']['total_unsupported_files']}")
    print("Class distribution:")
    for class_name, info in report["classes"].items():
        total_readable = report["summary"]["total_readable_images"]
        distribution = (
            f"{(info['readable_images'] / total_readable) * 100:.1f}%"
            if total_readable
            else "0.0%"
        )
        print(
            f"- {info['label']}: {info['readable_images']} readable "
            f"of {info['supported_images']} supported images ({distribution})"
        )
    print(f"Report saved to {REPORT_JSON}")
    print(f"Report saved to {REPORT_MD}")


if __name__ == "__main__":
    main()
