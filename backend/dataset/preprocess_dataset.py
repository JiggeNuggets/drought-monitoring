from __future__ import annotations

import json
from collections.abc import Iterator
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import cv2


DATASET_ROOT = Path(__file__).resolve().parent
RAW_ROOT = DATASET_ROOT / "raw"
PROCESSED_ROOT = DATASET_ROOT / "processed"
REPORT_JSON = DATASET_ROOT / "preprocessing_report.json"
REPORT_MD = DATASET_ROOT / "preprocessing_report.md"

CLASS_FOLDERS = {
    "dry": "Dry Soil",
    "moderate": "Moderate Soil",
    "wet": "Wet Soil",
}
SUPPORTED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
TARGET_SIZE = (224, 224)


def main() -> None:
    ensure_dataset_folders()
    report = preprocess_dataset()
    write_json_report(report)
    write_markdown_report(report)
    print_summary(report)


def ensure_dataset_folders() -> None:
    for class_name in CLASS_FOLDERS:
        (RAW_ROOT / class_name).mkdir(parents=True, exist_ok=True)
        (PROCESSED_ROOT / class_name).mkdir(parents=True, exist_ok=True)


def preprocess_dataset() -> dict[str, Any]:
    classes: dict[str, Any] = {}
    skipped_unreadable: list[str] = []
    skipped_unsupported: list[str] = []
    failed_writes: list[str] = []

    for class_name, label in CLASS_FOLDERS.items():
        raw_class_dir = RAW_ROOT / class_name
        processed_class_dir = PROCESSED_ROOT / class_name
        total_files = 0
        supported_count = 0
        processed_count = 0
        unreadable_count = 0
        unsupported_count = 0
        failed_write_count = 0

        for file_path in iter_visible_files(raw_class_dir):
            total_files += 1
            relative_path = str(file_path.relative_to(DATASET_ROOT))
            if file_path.suffix.lower() not in SUPPORTED_EXTENSIONS:
                unsupported_count += 1
                skipped_unsupported.append(relative_path)
                continue

            supported_count += 1
            image = cv2.imread(str(file_path))
            if image is None or image.size == 0:
                unreadable_count += 1
                skipped_unreadable.append(relative_path)
                if image is not None:
                    del image
                continue

            resized = cv2.resize(image, TARGET_SIZE, interpolation=cv2.INTER_AREA)
            output_path = build_output_path(
                file_path=file_path,
                raw_class_dir=raw_class_dir,
                processed_class_dir=processed_class_dir,
            )
            output_path.parent.mkdir(parents=True, exist_ok=True)
            write_ok = cv2.imwrite(
                str(output_path),
                resized,
                [int(cv2.IMWRITE_JPEG_QUALITY), 92],
            )
            if write_ok:
                processed_count += 1
            else:
                failed_write_count += 1
                failed_writes.append(relative_path)
            del image, resized

        classes[class_name] = {
            "label": label,
            "total_files": total_files,
            "supported_images": supported_count,
            "processed_images": processed_count,
            "skipped_unreadable": unreadable_count,
            "skipped_unsupported": unsupported_count,
            "failed_writes": failed_write_count,
        }

    return {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "dataset_root": str(DATASET_ROOT),
        "target_size": {
            "width": TARGET_SIZE[0],
            "height": TARGET_SIZE[1],
        },
        "supported_extensions": sorted(SUPPORTED_EXTENSIONS),
        "summary": {
            "total_files": sum(item["total_files"] for item in classes.values()),
            "total_supported_images": sum(
                item["supported_images"] for item in classes.values()
            ),
            "total_processed_images": sum(
                item["processed_images"] for item in classes.values()
            ),
            "total_skipped_unreadable": sum(
                item["skipped_unreadable"] for item in classes.values()
            ),
            "total_skipped_unsupported": sum(
                item["skipped_unsupported"] for item in classes.values()
            ),
            "total_failed_writes": sum(
                item["failed_writes"] for item in classes.values()
            ),
        },
        "classes": classes,
        "skipped_unreadable": skipped_unreadable,
        "skipped_unsupported": skipped_unsupported,
        "failed_writes": failed_writes,
    }


def iter_visible_files(root: Path) -> Iterator[Path]:
    for path in root.rglob("*"):
        if path.is_file() and not path.name.startswith("."):
            yield path


def build_output_path(
    file_path: Path,
    raw_class_dir: Path,
    processed_class_dir: Path,
) -> Path:
    relative_path = file_path.relative_to(raw_class_dir)
    suffix_token = file_path.suffix.lower().lstrip(".")
    output_name = f"{relative_path.stem}_{suffix_token}.jpg"
    return processed_class_dir / relative_path.with_name(output_name)


def write_json_report(report: dict[str, Any]) -> None:
    REPORT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")


def write_markdown_report(report: dict[str, Any]) -> None:
    lines = [
        "# Dataset Preprocessing Report",
        "",
        f"Generated: {report['generated_at']}",
        f"Target size: {report['target_size']['width']}x{report['target_size']['height']}",
        "",
        "## Class Summary",
        "",
        "| Class | Label | Total Files | Supported Images | Processed Images | Skipped Unreadable | Skipped Unsupported | Failed Writes |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]

    for class_name, info in report["classes"].items():
        lines.append(
            f"| {class_name} | {info['label']} | {info['total_files']} | "
            f"{info['supported_images']} | {info['processed_images']} | "
            f"{info['skipped_unreadable']} | {info['skipped_unsupported']} | "
            f"{info['failed_writes']} |"
        )

    lines.extend(
        [
            "",
            "## Summary",
            "",
            "- Processing mode: one image is opened, resized, saved, and released before the next image is read.",
            f"- Supported formats: {', '.join(report['supported_extensions'])}",
            f"- Total files checked: {report['summary']['total_files']}",
            f"- Total supported images: {report['summary']['total_supported_images']}",
            f"- Total processed images: {report['summary']['total_processed_images']}",
            f"- Total skipped unreadable: {report['summary']['total_skipped_unreadable']}",
            f"- Total skipped unsupported: {report['summary']['total_skipped_unsupported']}",
            f"- Total failed writes: {report['summary']['total_failed_writes']}",
            "",
            "## Skipped Unreadable Files",
            "",
        ]
    )
    lines.extend(format_file_list(report["skipped_unreadable"]))
    lines.extend(["", "## Skipped Unsupported Files", ""])
    lines.extend(format_file_list(report["skipped_unsupported"]))
    lines.extend(["", "## Failed Writes", ""])
    lines.extend(format_file_list(report["failed_writes"]))

    REPORT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")


def format_file_list(files: list[str]) -> list[str]:
    if not files:
        return ["- None"]
    return [f"- `{file_path}`" for file_path in files]


def print_summary(report: dict[str, Any]) -> None:
    print("Dataset preprocessing complete.")
    print("Processing mode: one image at a time.")
    print(f"Files checked: {report['summary']['total_files']}")
    print(f"Supported images: {report['summary']['total_supported_images']}")
    print(f"Processed images: {report['summary']['total_processed_images']}")
    print(f"Skipped unreadable: {report['summary']['total_skipped_unreadable']}")
    print(f"Skipped unsupported: {report['summary']['total_skipped_unsupported']}")
    print(f"Failed writes: {report['summary']['total_failed_writes']}")
    print(f"Report saved to {REPORT_JSON}")
    print(f"Report saved to {REPORT_MD}")


if __name__ == "__main__":
    main()
