return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = {
            "--query-driver= D:/Toolchain/ATfE-21.1.1/bin/clang.exe",
          },
        },
      },
    },
  },
}
