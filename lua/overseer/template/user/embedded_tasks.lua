local overseer = require("overseer")

return {
  generator = function(opts, cb)
    local build_params = {
      buildType = {
        type = "enum",
        name = "Build Type",
        choices = { "Debug", "Release" },
        desc = "Select build type (Debug/Release)",
        order = 1,
      },
    }

    local function get_vars(params)
      local b_type = params.buildType or "Debug"
      local elf_path = string.format("build/%s/STM32H743IIT6.elf", b_type)
      return {
        type = b_type,
        elf = elf_path,
        build_dir = string.format("build/%s", b_type),
      }
    end

    local logic = {}

    logic.configure = function(params)
      return {
        cmd = { "cmake" },
        args = { "--preset", params.buildType },
        components = {
          "default",
          { "on_output_quickfix", open = false },
          "unique",
        },
      }
    end

    logic.build = function(params)
      return {
        cmd = { "cmake" },
        args = { "--build", "--preset", params.buildType },
        components = {
          "default",
          { "on_output_quickfix", open = false },
        },
      }
    end

    logic.clean = function(params)
      local vars = get_vars(params)
      return {
        cmd = { "cmake" },
        args = { "--build", vars.build_dir, "--target", "clean" },
        components = { "default" },
      }
    end

    logic.flash_openocd = function(params)
      local vars = get_vars(params)
      return {
        cmd = { "openocd" },
        args = {
          "-f",
          "interface/cmsis-dap.cfg",
          "-f",
          "target/stm32h7x.cfg",
          "-c",
          string.format("program ./%s verify reset exit", vars.elf),
        },
        components = { "default" },
      }
    end

    logic.flash_pyocd = function(params)
      local vars = get_vars(params)
      return {
        cmd = { "pyocd" },
        args = { "flash", "-t", "stm32h743xx", vars.elf },
        components = { "default" },
      }
    end

    local templates = {
      {
        name = "🔧 Configure",
        params = build_params,
        builder = logic.configure,
      },
      {
        name = "🔨 Build",
        params = build_params,
        builder = logic.build,
      },
      {
        name = "🧹 Clean",
        params = build_params,
        builder = logic.clean,
      },
      {
        name = "📥 Flash (OpenOCD)",
        params = build_params,
        builder = logic.flash_openocd,
      },
      {
        name = "📥 Flash (pyOCD)",
        params = build_params,
        builder = logic.flash_pyocd,
      },
      {
        name = "🧹->🔨 (Clean -> Build)",
        params = build_params,
        builder = function(params)
          local task_def = logic.build(params)
          task_def.depends = {
            { "🧹 Clean", params = params },
          }
          return task_def
        end,
      },
      {
        name = "🔨->📥 (Build -> OpenOCD)",
        params = build_params,
        builder = function(params)
          local task_def = logic.flash_openocd(params)
          task_def.depends = {
            { "🔨 Build", params = params },
          }
          return task_def
        end,
      },
      {
        name = "🔨->📥 (Build -> pyOCD)",
        params = build_params,
        builder = function(params)
          local task_def = logic.flash_pyocd(params)
          task_def.depends = {
            { "🔨 Build", params = params },
          }
          return task_def
        end,
      },
      {
        name = "🧹->🔨->📥 (Clean -> Build -> OpenOCD)",
        params = build_params,
        builder = function(params)
          local task_def = logic.flash_openocd(params)
          task_def.depends = {
            { "🧹->🔨 (Clean -> Build)", params = params },
          }
          return task_def
        end,
      },
    }

    cb(templates)
  end,
}
