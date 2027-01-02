"""Side-by-side CPU and instruction charts for the 15 native workloads."""

import xml.etree.ElementTree as ET

from release05.report import CC, COLORS, TASKS, value


def chart(data, *, title, heading, instructions, footer, build_label="FTFTLC   ·   -O3"):
    svg = ET.Element(
        "svg",
        xmlns="http://www.w3.org/2000/svg",
        viewBox="0 0 1120 1296",
        width="1120",
        height="1296",
        role="img",
    )
    ET.SubElement(svg, "title").text = title
    ET.SubElement(svg, "desc").text = (
        f"Process CPU microseconds and {instructions.lower()} per task. Shorter bars are better. Exact values appear in results.md."
    )

    def rect(x, y, width, height, color):
        ET.SubElement(
            svg,
            "rect",
            x=str(x),
            y=str(y),
            width=str(width),
            height=str(height),
            fill=color,
            rx="2",
        )

    def label(x, y, text, size=16, color="#172f49", bold=False, right=False):
        ET.SubElement(
            svg,
            "text",
            x=str(x),
            y=str(y),
            fill=color,
            **{
                "font-family": "Arial, Helvetica, sans-serif",
                "font-size": str(size),
                "font-weight": "bold" if bold else "normal",
                "text-anchor": "end" if right else "start",
            },
        ).text = text

    rect(0, 0, 1120, 1296, "#fff")
    label(22, 38, heading, 25, bold=True)
    label(1096, 37, build_label, 18, COLORS[0], True, True)
    for i, (name, col) in enumerate(zip(CC.values(), COLORS)):
        x = 24 + i * 149
        rect(x, 62, 18, 11, col)
        label(x + 26, 74, name, 16, col, True)
    label(1096, 74, "Lower is better   ·   Independent scales per task", 15, right=True)
    rect(10, 91, 1100, 42, "#172f49")
    for x, title in [
        (24, "Workload"),
        (200, "Process CPU time (µs)"),
        (666, instructions),
    ]:
        label(x, 118, title, 18, "#fff", True)
    for i, (task, name) in enumerate(TASKS.items()):
        y = 133 + i * 75
        if not i % 2:
            rect(10, y, 1100, 75, "#f1f5f9")
        label(24, y + 43, name, bold=True)
        for x, key in [(200, "cpu_us"), (666, "instructions")]:
            rect(x - 16, y, 1, 75, "#d0dbe7")
            nums = [data[task][cc][key] for cc in CC]
            for j, (n, col) in enumerate(zip(nums, COLORS)):
                top = y + 7 + 17 * j
                rect(x, top, round(323 * n / max(nums), 3), 10, col)
                label(x + 426, top + 10, value(n, key), 14, col, n == min(nums), True)
    label(
        24,
        1284,
        footer,
        15,
    )
    ET.indent(svg)
    return ET.tostring(svg, encoding="unicode") + "\n"
