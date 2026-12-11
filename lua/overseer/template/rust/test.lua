return {
  name = "cargo-test",
  builder = function()
    return {
      cmd = { "cargo", "nextest", "run" },
      components = {
        "default",
      },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob("Cargo.toml") ~= ""
    end,
  },
}
