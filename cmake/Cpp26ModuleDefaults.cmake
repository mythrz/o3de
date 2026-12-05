#
# Copyright (c) Contributors to the Open 3D Engine Project.
# For complete copyright and license terms please see the LICENSE at the root of this distribution.
#
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
#

# Opt-in C++26 module flag normalization for O3DE module-bearing gems.
#
# Including this file has zero effect on non-module O3DE targets. Only targets
# that explicitly call `o3de_apply_cpp26_module_defaults(<target>)` or link
# `O3DE::Cpp26ModuleFlags` receive these flags.
#
# Purpose:
#   When multiple C++26 gems enable `import std;` under CMake 4.5 + Ninja
#   Multi-Config + GCC 16+, any divergence in BMI-affecting compile options or
#   preprocessor definitions causes CMake/Ninja to synthesize duplicate `std.cc`
#   BMI targets (or fail with BMI mismatch errors). This helper normalizes the
#   canonical BMI-affecting flag tuple so all participating Tier 1 targets share
#   a single `std` BMI per build configuration (debug / profile / release).
#
# Standalone builds outside O3DE (CMake 4.5):
#   CMake 4.5 gates `CXX_MODULE_STD ON` (`import std;`) behind the experimental
#   `CMAKE_EXPERIMENTAL_CXX_IMPORT_STD` UUID, which must be set *before*
#   `project()` in standalone `Code/Modules/CMakeLists.txt` builds. O3DE sets
#   this variable during engine bootstrap; standalone builds outside O3DE must
#   set the matching CMake 4.5 UUID (or pass `-DCMAKE_EXPERIMENTAL_CXX_IMPORT_STD=...`)
#   before invoking `project()`.

include_guard(GLOBAL)

if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU"
   AND CMAKE_CXX_COMPILER_VERSION VERSION_GREATER_EQUAL "16.0")
    set(O3DE_CPP26_MODULE_DEFAULTS_AVAILABLE TRUE CACHE INTERNAL
        "Whether Cpp26ModuleDefaults.cmake is supported by the active C++ compiler")
else()
    set(O3DE_CPP26_MODULE_DEFAULTS_AVAILABLE FALSE CACHE INTERNAL
        "Whether Cpp26ModuleDefaults.cmake is supported by the active C++ compiler")
endif()

if(O3DE_CPP26_MODULE_DEFAULTS_AVAILABLE AND NOT TARGET O3DE::Cpp26ModuleFlags)
    add_library(o3de_cpp26_module_flags INTERFACE)
    add_library(O3DE::Cpp26ModuleFlags ALIAS o3de_cpp26_module_flags)

    target_compile_features(o3de_cpp26_module_flags INTERFACE cxx_std_26)

    # Canonical BMI-affecting flag tuple shared across participating C++26 module targets:
    #   -fexceptions                          : C++26 domain modules use exceptions internally
    #                                           (caught at the noexcept .Bridge firewall)
    #   -ffp-contract=off                     : deterministic FP math across inline/template .ixx
    #   -freflection                          : C++26 reflection support (P2996)
    #   -fcontracts / ignore                  : enforce P2900 contracts in Debug/Profile;
    #                                           ignore in Release with zero stdc++exp dependency
    target_compile_options(o3de_cpp26_module_flags INTERFACE
        -fexceptions
        -ffp-contract=off
        -freflection
        $<IF:$<CONFIG:Debug,Profile>,-fcontracts,-fcontract-evaluation-semantic=ignore>
    )

    target_link_libraries(o3de_cpp26_module_flags INTERFACE
        $<$<CONFIG:Debug,Profile>:stdc++exp>
    )
endif()

# Applies the canonical C++26 module properties, BMI-normalized flags, and
# strict private warnings (with -Werror intentionally OFF) to `<target>`.
# Optional second argument: PUBLIC (default, for .Modules libraries) or PRIVATE
# (for .Bridge / .TestImpl leaves consumed by C++20 O3DE targets).
function(o3de_apply_cpp26_module_defaults target_name)
    if(NOT O3DE_CPP26_MODULE_DEFAULTS_AVAILABLE OR NOT TARGET O3DE::Cpp26ModuleFlags)
        message(FATAL_ERROR
            "o3de_apply_cpp26_module_defaults requires GNU GCC >= 16.0 "
            "(detected: ${CMAKE_CXX_COMPILER_ID} ${CMAKE_CXX_COMPILER_VERSION}).")
    endif()

    if(NOT TARGET "${target_name}")
        message(FATAL_ERROR
            "o3de_apply_cpp26_module_defaults: '${target_name}' is not a valid CMake target.")
    endif()

    set(_o3de_cpp26_vis "PUBLIC")
    if(ARGC GREATER 1)
        set(_o3de_cpp26_vis "${ARGV1}")
    endif()

    set_target_properties("${target_name}" PROPERTIES
        CXX_STANDARD 26
        CXX_STANDARD_REQUIRED ON
        CXX_EXTENSIONS OFF
        CXX_SCAN_FOR_MODULES ON
        CXX_MODULE_STD ON
        POSITION_INDEPENDENT_CODE ON
    )

    target_link_libraries("${target_name}" ${_o3de_cpp26_vis} O3DE::Cpp26ModuleFlags)

    # Strict warnings are PRIVATE so they never perturb consumer BMIs; -Werror stays OFF.
    target_compile_options("${target_name}" PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -Wshadow
    )
endfunction()
