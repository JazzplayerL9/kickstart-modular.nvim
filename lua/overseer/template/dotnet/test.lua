return {
  name = "dotnet-test",
  builder = function()
    return {
      cmd = { "dotnet", "test" },
      components = {
        "default",
      },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob("*.sln") ~= "" or vim.fn.glob("*.csproj") ~= ""
    end,
  },
}
