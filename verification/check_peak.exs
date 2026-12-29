# Compile once, then give each checker the same theorem and its dependencies.
defmodule PeakProof do
  @moduledoc false

  def run do
    root = Path.join(System.tmp_dir!(), "booking-peak-#{System.pid()}")
    File.mkdir!(root)

    try do
      "Lean (version 4.36.0," <> _ = command("lean", ["--version"])
      object = Path.join(root, "Occupancy.olean")
      axioms = command("lean", ["-DwarningAsError=true", "-o", object, "Occupancy.lean"])
      IO.write(axioms)

      true =
        String.trim(axioms) == "'Occupancy.exact_peak' depends on axioms: [propext, Quot.sound]"

      data =
        command("leanexport", ["Occupancy", "--", "Occupancy.exact_peak"],
          env: [{"LEAN_PATH", root}]
        )

      file = Path.join(root, "peak.ndjson")
      File.write!(file, data)
      settings = Path.join(root, "check.json")

      File.write!(
        settings,
        JSON.encode!(%{
          use_stdin: false,
          export_file_path: file,
          permitted_axioms: ["propext", "Quot.sound"],
          unpermitted_axiom_hard_error: true,
          num_threads: 2,
          nat_extension: true,
          string_extension: true
        })
      )

      for {tool, args} <- [
            {"nanoda_bin", [settings]},
            {"leanchecker-paranoid", ["--silent", "--from-export", file]},
            {"lean4lean", ["--import", file]},
            {"con-leche", ["--verified", "--jobs=2", file]},
            {"con-ron", ["--verified", "--jobs=2", file]}
          ] do
        IO.puts("Checking Occupancy.exact_peak with #{tool}")
        IO.write(command(tool, args))
      end
    after
      File.rm_rf!(root)
    end
  end

  defp command(tool, args, options \\ []) do
    case System.cmd(tool, args, options) do
      {output, 0} -> output
      {output, status} -> raise "#{tool} exited with status #{status}\n#{output}"
    end
  end
end

PeakProof.run()
