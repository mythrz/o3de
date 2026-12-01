cmake_minimum_required(VERSION 4.5)
project(${NameLower}_modules VERSION 1.0.0 LANGUAGES CXX)

if(NOT CMAKE_CONFIGURATION_TYPES AND NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "Default build type for standalone builds" FORCE)
endif()

if(NOT DEFINED RZDMYTH_GEMS_ROOT)
    get_filename_component(RZDMYTH_GEMS_ROOT "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
endif()

option(${NameUpper}_BUILD_TESTS "Build standalone ${Name} C++26 module unit tests" ${PROJECT_IS_TOP_LEVEL})

if(NOT TARGET O3DE::Cpp26ModuleFlags)
    list(APPEND CMAKE_MODULE_PATH
        "${RZDMYTH_GEMS_ROOT}/../Engines/development/o3de/cmake"
    )
    if(DEFINED ENV{O3DE_ENGINE_PATH})
        list(APPEND CMAKE_MODULE_PATH "$ENV{O3DE_ENGINE_PATH}/cmake")
    endif()
    include(Cpp26ModuleDefaults OPTIONAL)
endif()

if(NOT TARGET O3DE::Cpp26ModuleFlags)
    if(NOT (CMAKE_CXX_COMPILER_ID STREQUAL "GNU"
            AND CMAKE_CXX_COMPILER_VERSION VERSION_GREATER_EQUAL "16.0"))
        message(FATAL_ERROR
            "${NameLower}_modules requires GNU GCC >= 16.0 "
            "(detected: ${CMAKE_CXX_COMPILER_ID} ${CMAKE_CXX_COMPILER_VERSION}).")
    endif()

    add_library(o3de_cpp26_module_flags INTERFACE)
    add_library(O3DE::Cpp26ModuleFlags ALIAS o3de_cpp26_module_flags)
    target_compile_features(o3de_cpp26_module_flags INTERFACE cxx_std_26)
    target_compile_options(o3de_cpp26_module_flags INTERFACE
        -fexceptions
        -ffp-contract=off
        -freflection
        $<IF:$<CONFIG:Debug,Profile>,-fcontracts,-fcontract-evaluation-semantic=ignore>
    )
    target_link_libraries(o3de_cpp26_module_flags INTERFACE
        $<$<CONFIG:Debug,Profile>:stdc++exp>
    )

    function(o3de_apply_cpp26_module_defaults target_name)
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
        target_compile_options("${target_name}" PRIVATE
            -Wall
            -Wextra
            -Wpedantic
            -Wshadow
        )
    endfunction()
endif()

if(NOT TARGET rzDmyth::${Name}.Modules)
    add_library(${NameLower}_modules STATIC)
    add_library(rzDmyth::${Name}.Modules ALIAS ${NameLower}_modules)
    set_target_properties(${NameLower}_modules PROPERTIES
        OUTPUT_NAME ${NameLower}_modules
        UNITY_BUILD OFF
    )
    o3de_apply_cpp26_module_defaults(${NameLower}_modules)

    target_sources(${NameLower}_modules
        PUBLIC
            FILE_SET CXX_MODULES
            BASE_DIRS "${CMAKE_CURRENT_LIST_DIR}"
            FILES
                ${Name}Core.ixx
    )
endif()

if(${NameUpper}_BUILD_TESTS)
    enable_testing()
    add_executable(${NameLower}_core_tests
        Tests/${NameLower}_core_tests.cpp
    )
    o3de_apply_cpp26_module_defaults(${NameLower}_core_tests PRIVATE)
    target_link_libraries(${NameLower}_core_tests PRIVATE rzDmyth::${Name}.Modules)
    add_test(NAME ${NameLower}.core_tests COMMAND ${NameLower}_core_tests)
endif()
