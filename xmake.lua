-- xmake.lua for NootedRedOpt (requires Lilu + MacKernelSDK)
add_rules("mode.debug", "mode.release")

target("NootedRedOpt")
    set_kind("binary")
    add_rules("kext")
    set_plat("macosx")
    set_arch("x86_64")
    add_defines("MODULE_VERSION=1.0.0", "PRODUCT_NAME=NootedRedOpt")
    add_includedirs("NootedRedOpt", "Lilu/Lilu/Headers", "MacKernelSDK/Headers")
    add_files(
        "NootedRedOpt/NootedRedOpt.cpp",
        "NootedRedOpt/PluginStart.cpp",
        "Lilu/Lilu/Library/plugin_start.cpp"
    )
    add_cxflags("-fno-rtti", "-fno-exceptions", "-fvisibility=hidden", "-fvisibility-inlines-hidden", {force = true})
