return {
  name = "dotnet-build",
  builder = function()
    return {
      cmd = { "dotnet", "build" },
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
