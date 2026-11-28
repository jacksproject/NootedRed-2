-- xmake.lua for NootedRedOpt (builds a macOS kernel extension bundle with Lilu + MacKernelSDK)
add_rules("mode.debug", "mode.release")

target("NootedRedOpt")
    set_kind("binary")
    set_plat("macosx")
    set_arch("x86_64")
    set_toolchains("xcode")
    add_defines("MODULE_VERSION=1.0.0", "PRODUCT_NAME=NootedRedOpt")
    add_includedirs(
        "NootedRedOpt",
        "Lilu/Lilu",
        "Lilu/Lilu/Headers",
        "MacKernelSDK/Headers"
    )
    add_files(
        "NootedRedOpt/NootedRedOpt.cpp",
        "NootedRedOpt/PluginStart.cpp",
        "Lilu/Lilu/Library/plugin_start.cpp"
    )
    add_cxflags(
        "-mkernel",
        "-fno-builtin",
        "-fno-rtti",
        "-fno-exceptions",
        "-fno-common",
        "-fvisibility=hidden",
        "-fvisibility-inlines-hidden",
        "-D__x86_64__",
        "-D__MACOS__",
        "-DKERNEL",
        "-DKERNEL_PRIVATE",
        "-DDRIVER_PRIVATE",
        "-DAPPLE",
        "-DNeXT",
        {force = true}
    )
    add_ldflags(
        "-mkernel",
        "-nostdlib",
        "-lkmod",
        "-lkmodc++",
        "-lcc_kext",
        "-Wl,-kext",
        "-Wl,-fatal_warnings",
        {force = true}
    )
    after_build(function (target)
        import("core.project.config")
        local mode = config.mode() or "release"
        local kext_dir = path.join(config.buildir(), "macosx", "x86_64", mode, "NootedRedOpt.kext")
        local contents_dir = path.join(kext_dir, "Contents")
        local macos_dir = path.join(contents_dir, "MacOS")
        os.mkdir(macos_dir)
        os.cp("NootedRedOpt/Info.plist", path.join(contents_dir, "Info.plist"))
        os.cp(target:targetfile(), path.join(macos_dir, "NootedRedOpt"))
    end)
