from functions.bench_style import (
    bench_render_ansi,
    bench_render_ansi256,
    bench_render_ansi256_profile_color,
    bench_render_ansi_profile_color,
    bench_render_as_color,
    bench_render_ascii,
    bench_render_ascii_profile_color,
    bench_render_many_ansi,
    bench_render_many_ansi256,
    bench_render_many_ansi256_profile_color,
    bench_render_many_ansi_profile_color,
    bench_render_many_ascii,
    bench_render_many_ascii_profile_color,
    bench_render_many_true_color,
    bench_render_many_true_color_profile_color,
    bench_render_true_color,
    bench_render_true_color_profile_color,
    bench_render_with_background_color,
)
from functions.bench_transform import (
    bench_dedent,
    bench_indent,
    bench_margin,
    bench_padding,
    bench_truncate,
    bench_word_wrap,
    bench_wrap,
)
from std import benchmark, pathlib, time
from std.benchmark import Bench, BenchConfig, Bencher, BenchId, BenchMetric, ThroughputMeasure
from std.pathlib import Path
from std.python import Python, PythonObject
from std.sys import argv


comptime BenchResults = Dict[String, Float64]

def run_benchmarks(mut m: Bench) raises:
    var args = argv()
    var print_relative = False
    var overwrite = False

    for i in range(len(args)):
        if args[i] == "--print-relative":
            print_relative = True
        if args[i] == "--overwrite":
            overwrite = True

    var report_str: String
    if print_relative or overwrite:
        report_str = capture_report(m)
        print(report_str)
    else:
        m.dump_report()
        return

    var new_results = parse_report(report_str)

    if print_relative:
        var old_content: String = ""
        try:
            with open("bench_result.txt", "r") as f:
                old_content = f.read()
        except:
            print("Could not read bench_result.txt for comparison")
        var old_results = parse_report(old_content)
        print_relative_performance(old_results^, new_results^)

    if overwrite:
        write_report(report_str)


def capture_report(mut m: Bench) raises -> String:
    var os = Python.import_module("os")
    var sys_py = Python.import_module("sys")
    var io = Python.import_module("io")

    # Create pipe
    var r_w = os.pipe()  # Returns (r, w) tuple
    var r = r_w[0]
    var w = r_w[1]

    var stdout_fd = sys_py.stdout.fileno()
    var saved_stdout = os.dup(stdout_fd)

    # Redirect stdout to pipe
    _ = os.dup2(w, stdout_fd)

    m.dump_report()

    # Flush and restore
    _ = sys_py.stdout.flush()
    _ = os.dup2(saved_stdout, stdout_fd)
    _ = os.close(w)

    # Read from pipe
    var file_obj = os.fdopen(r)
    var content = file_obj.read()

    return String(content)


def parse_report(report: String) raises -> BenchResults:
    var lines = report.split("\n")
    var results = BenchResults()

    # Find header index
    var header_idx = -1
    var col_idx = -1
    for i in range(len(lines)):
        if "DataMovement (GB/s)" in lines[i]:
            header_idx = i
            var parts = lines[i].split("|")
            for j in range(len(parts)):
                if "DataMovement (GB/s)" in parts[j]:
                    col_idx = j
            break

    if header_idx == -1 or col_idx == -1:
        return results^

    for i in range(header_idx + 1, len(lines)):
        var line = lines[i]
        if not line or line.strip().startswith("-"):
            continue
        var parts = line.split("|")
        if len(parts) > col_idx:
            var name = parts[1].strip()
            var val_str = parts[col_idx].strip()
            try:
                # Try direct Float64 parsing from string
                var val_flt = Float64(val_str)
                results[String(name)] = val_flt
            except:
                pass

    return results^


def to_column(value: Float64, width: Int) -> String:
    """Renders `value` for a fixed-width column.

    `String(Float64)` has no fixed length: `0.6` renders as three characters
    while `0.6000000000000001` renders as eighteen. Slicing blindly to the
    column width asserts whenever a value happens to land on a short
    representation, so shorter values are returned as they are.

    Args:
        value: The number to render.
        width: The maximum number of characters to keep.

    Returns:
        The rendered value, at most `width` characters long.
    """
    var text = String(value)
    if text.byte_length() <= width:
        return text^

    return String(text[byte=0:width])


def print_relative_performance(
    var old_results: BenchResults,
    var new_results: BenchResults,
) raises:
    print("")
    print("Relative Performance (GB/s vs bench_result.txt)")
    print(
        "---------------------------------------------------------------------------------------------------------"
    )
    print(
        "| Benchmark Name                                | Old (GB/s) | New"
        " (GB/s) | Diff       | Speedup     |"
    )
    print(
        "|-----------------------------------------------|------------|------------|------------|-------------|"
    )

    for item in new_results.items():
        var name = item.key
        var new_val = item.value

        var name_pad = name
        while name_pad.byte_length() < 45:
            name_pad = name_pad + " "

        if name in old_results:
            var old_val = old_results[name]
            var diff_pct = (new_val - old_val) / old_val * 100.0
            var speedup = new_val / old_val

            var sign = "+" if diff_pct >= 0 else ""
            var diff_str = String(sign, to_column(diff_pct, 3), "%")
            var speedup_str = String(to_column(speedup, 3), "x")
            var old_str = to_column(old_val, 6)
            var new_str = to_column(new_val, 6)

            # Pad output manually (inefficient but works without formatting lib)
            var pad_len = 10
            while old_str.byte_length() < pad_len:
                old_str = old_str + " "
            while new_str.byte_length() < pad_len:
                new_str = new_str + " "
            while diff_str.byte_length() < pad_len:
                diff_str = diff_str + " "
            while speedup_str.byte_length() < 11:
                speedup_str = speedup_str + " "

            # Color the diff/speedup columns. Apply after padding so the visual
            # column widths stay aligned (ANSI escapes are zero-width).
            # Threshold: ±1% to avoid coloring obvious noise.
            comptime ANSI_GREEN = "\x1b[32m"
            comptime ANSI_RED = "\x1b[31m"
            comptime ANSI_RESET = "\x1b[0m"
            if diff_pct > 1.0:
                diff_str = ANSI_GREEN + diff_str + ANSI_RESET
                speedup_str = ANSI_GREEN + speedup_str + ANSI_RESET
            elif diff_pct < -1.0:
                diff_str = ANSI_RED + diff_str + ANSI_RESET
                speedup_str = ANSI_RED + speedup_str + ANSI_RESET

            print(
                "| "
                + name_pad
                + " | "
                + old_str
                + " | "
                + new_str
                + " | "
                + diff_str
                + " | "
                + speedup_str
                + " |"
            )
        else:
            var new_str = to_column(new_val, 6)
            while new_str.byte_length() < 10:
                new_str = new_str + " "

            print(
                "| "
                + name_pad
                + " | N/A        | "
                + new_str
                + " | N/A        | N/A         |"
            )

    print(
        "---------------------------------------------------------------------------------------------------------"
    )
    print("")


def write_report(report: String) raises:
    var header = String("Run on unknown system")
    try:
        var platform = Python.import_module("platform")
        var system = String(platform.system())

        var cpu_info = String("")
        if system == "Darwin":
            var subprocess = Python.import_module("subprocess")
            # Try to get MacOS CPU brand string
            try:
                var cmd = Python.evaluate(
                    "['sysctl', '-n', 'machdep.cpu.brand_string']"
                )
                var res = subprocess.check_output(cmd).decode("utf-8").strip()
                cpu_info = String(res)

                var cmd_cores = Python.evaluate(
                    "['sysctl', '-n', 'hw.physicalcpu']"
                )
                var cores = (
                    subprocess.check_output(cmd_cores).decode("utf-8").strip()
                )

                var cmd_mem = Python.evaluate("['sysctl', '-n', 'hw.memsize']")
                var mem_bytes = (
                    subprocess.check_output(cmd_mem).decode("utf-8").strip()
                )
                # Use Python to format bytes to GB
                var mem_gb_py = Python.evaluate(
                    "'{:.2f}'.format(" + String(mem_bytes) + "/(1024**3))"
                )
                var mem_gb = String(mem_gb_py)

                cpu_info = (
                    cpu_info
                    + "\nCores: "
                    + String(cores)
                    + "\nMemory: "
                    + mem_gb
                    + " GB"
                )
            except:
                pass

        if cpu_info.byte_length() == 0:
            cpu_info = (
                String(platform.machine()) + " " + String(platform.processor())
            )

        header = (
            "Run on "
            + String(system)
            + " "
            + String(platform.release())
            + "\nCPU: "
            + cpu_info
        )
    except:
        pass

    var content = header + "\n\n" + report
    with open("bench_result.txt", "w") as f:
        f.write(content)
    print("Updated bench_result.txt")


def get_gbs_measure(input: String) raises -> ThroughputMeasure:
    return ThroughputMeasure(BenchMetric.bytes, input.byte_length())


def run[
    FuncType: def(mut Bencher, String) raises -> None, //
](mut m: Bench, func: FuncType, name: String, data: String) raises:
    m.bench_with_input(func, BenchId(name), data, [get_gbs_measure(data)])


def run[FuncType: def(mut Bencher) raises -> None, //](mut m: Bench, func: FuncType, name: String) raises:
    m.bench_function(func, BenchId(name))


def main() raises:
    var config = BenchConfig()
    config.verbose_timing = True
    config.flush_denormals = True
    config.show_progress = True
    var bench_config = Bench(config^)

    comptime text = "Hello World!"
    run(bench_config, bench_render_ascii, "bench_render_ascii", text)
    run(bench_config, bench_render_ascii_profile_color, "bench_render_ascii_profile_color", text)
    run(bench_config, bench_render_ansi, "bench_render_ansi", text)
    run(bench_config, bench_render_ansi_profile_color, "bench_render_ansi_profile_color", text)
    run(bench_config, bench_render_ansi256, "bench_render_ansi256", text)
    run(bench_config, bench_render_ansi256_profile_color, "bench_render_ansi256_profile_color", text)
    run(bench_config, bench_render_true_color, "bench_render_true_color", text)
    run(bench_config, bench_render_true_color_profile_color, "bench_render_true_color_profile_color", text)
    run(bench_config, bench_render_as_color, "bench_render_as_color", text)
    run(bench_config, bench_render_with_background_color, "bench_render_with_background_color", text)

    run(bench_config, bench_render_many_ascii, "bench_render_many_ascii", text)
    run(bench_config, bench_render_many_ascii_profile_color, "bench_render_many_ascii_profile_color", text)
    run(bench_config, bench_render_many_ansi, "bench_render_many_ansi", text)
    run(bench_config, bench_render_many_ansi_profile_color, "bench_render_many_ansi_profile_color", text)
    run(bench_config, bench_render_many_ansi256, "bench_render_many_ansi256", text)
    run(bench_config, bench_render_many_ansi256_profile_color, "bench_render_many_ansi256_profile_color", text)
    run(bench_config, bench_render_many_true_color, "bench_render_many_true_color", text)
    run(bench_config, bench_render_many_true_color_profile_color, "bench_render_many_true_color_profile_color", text)

    # print("Running bench_render_big_file")
    # report = benchmark.run[bench_render_big_file](max_iters=10)
    # report.print(benchmark.Unit.ms)

    var path = String(pathlib._dir_of_current_file()) + "/data/big.txt"
    var data: String
    with open(path, "r") as file:
        data = file.read()

    run(bench_config, bench_indent, "Indent", data)
    run(bench_config, bench_dedent, "Dedent", data)
    run(bench_config, bench_margin, "Margin", data)
    run(bench_config, bench_word_wrap, "WordWrap", data)
    run(bench_config, bench_wrap, "Wrap", data)
    run(bench_config, bench_truncate, "Truncate", data)
    run(bench_config, bench_padding, "Padding", data)

    run_benchmarks(bench_config)

    # bench_config.dump_report()
