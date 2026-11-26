CMAKE_MINIMUM_REQUIRED(VERSION 3.20 FATAL_ERROR)

# --- Project configuration
PROJECT(GLF90W
    VERSION 0.2.1
    DESCRIPTION "Fortran bindings for GLFW."
    HOMEPAGE_URL https://github.com/gadjalin/glf90w.git
    LANGUAGES C Fortran
)

MESSAGE(STATUS "Setting up GLF90W ${GLF90W_VERSION_MAJOR}-${GLF90W_VERSION_MINOR}.${GLF90W_VERSION_PATCH}")

SET_PROPERTY(GLOBAL PROPERTY USE_FOLDER ON)
SET(CMAKE_DEBUG_POSTFIX -d)

GET_PROPERTY(USE_MULTI_CONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
IF(USE_MULTI_CONFIG)
    SET(CMAKE_CONFIGURATION_TYPES "Debug;Release" CACHE STRING "" FORCE)
ELSE()
    IF(NOT CMAKE_BUILD_TYPE)
        SET(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
    ENDIF()
    SET_PROPERTY(CACHE CMAKE_BUILD_TYPE PROPERTY HELPSTRING "Select build type")
    SET_PROPERTY(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS "Debug;Release")
    MESSAGE(STATUS "Using configuration type ${CMAKE_BUILD_TYPE}")

    SET(CMAKE_EXPORT_COMPILE_COMMANDS ON)
    SET(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}")
    SET(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}")
    SET(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}")
ENDIF()

OPTION(BUILD_SHARED_LIBS "Build shared libraries." OFF)

# TODO Fortran 2023 support. And 2008 for compatibility?
# Currently clashes with definition of f_c_string in glf90w.F90
IF(CMAKE_Fortran_COMPILER_ID STREQUAL "GNU")
    # Language Standard
    ADD_COMPILE_OPTIONS("$<$<COMPILE_LANGUAGE:Fortran>:-std=f2018>")
    # Debug
    ADD_COMPILE_OPTIONS("$<$<AND:$<COMPILE_LANGUAGE:Fortran>,$<CONFIG:Debug>>:-fbacktrace>")
    ADD_COMPILE_OPTIONS("$<$<COMPILE_LANGUAGE:Fortran>:-Wall;-Wextra;-Wimplicit-interface;-Wimplicit-procedure>")
    # Optimisation
    ADD_COMPILE_OPTIONS("$<$<AND:$<COMPILE_LANGUAGE:Fortran>,$<CONFIG:Debug>>:-fcheck=all;-Og;-g>")
    ADD_COMPILE_OPTIONS("$<$<AND:$<COMPILE_LANGUAGE:Fortran>,$<CONFIG:Release>>:-O3>")
    # Enforce no implicit typing
    ADD_COMPILE_OPTIONS("$<$<COMPILE_LANGUAGE:Fortran>:-fimplicit-none>")
ELSEIF(CMAKE_Fortran_COMPILER_ID STREQUAL "Intel" OR CMAKE_Fortran_COMPILER_ID STREQUAL "IntelLLVM")
    # Language Standard
    ADD_COMPILE_OPTIONS("$<$<COMPILE_LANGUAGE:Fortran>:-stand;f2018>")
    # Debug
    ADD_COMPILE_OPTIONS("$<$<AND:$<COMPILE_LANGUAGE:Fortran>,$<CONFIG:Debug>>:-traceback>")
    ADD_COMPILE_OPTIONS("$<$<COMPILE_LANGUAGE:Fortran>:-warn;all>")
    # Optimisation
    ADD_COMPILE_OPTIONS("$<$<AND:$<COMPILE_LANGUAGE:Fortran>,$<CONFIG:Debug>>:-check;all;-debug;all;-g>")
    ADD_COMPILE_OPTIONS("$<$<AND:$<COMPILE_LANGUAGE:Fortran>,$<CONFIG:Release>>:-O3;-vec>")
ELSE()
    MESSAGE(WARNING
        "Unsupported Fortran compiler: ${CMAKE_Fortran_COMPILER_ID}."
        "Please use \"-DCMAKE_Fortran_FLAGS=...\" in the meantime and report the issue to the project maintainer."
    )
ENDIF()

# --- Build GLFW library
ADD_SUBDIRECTORY(glfw)

# --- Generate GLFW constants as Fortran parameters
FIND_PACKAGE(Python3 REQUIRED COMPONENTS Interpreter)

# Generated next to glf90w.F90 so that '#include "glf90w_constants.inc"' resolves
# relative to the including file (the file is ignored by git)
SET(GLF90W_CONSTANTS_INC "${PROJECT_SOURCE_DIR}/src/glf90w_constants.inc")
SET(GLF90W_GLFW_HEADER "${PROJECT_SOURCE_DIR}/glfw/include/GLFW/glfw3.h")

ADD_CUSTOM_COMMAND(
    OUTPUT ${GLF90W_CONSTANTS_INC}
    COMMAND Python3::Interpreter
            ${PROJECT_SOURCE_DIR}/tools/gen_constants.py
            ${GLF90W_GLFW_HEADER}
            ${GLF90W_CONSTANTS_INC}
    DEPENDS ${PROJECT_SOURCE_DIR}/tools/gen_constants.py ${GLF90W_GLFW_HEADER}
    COMMENT "Generating GLFW constants for GLF90W"
    VERBATIM
)

# --- Build GLF90W Fortran bindings
ADD_LIBRARY(glf90w)

SET_TARGET_PROPERTIES(glf90w PROPERTIES
    OUTPUT_NAME glf90w
    VERSION ${GLF90W_VERSION_MAJOR}.${GLF90W_VERSION_MINOR}
    SOVERSION ${GLF90W_VERSION_MAJOR}
    POSITION_INDEPENDENT_CODE ON
    Fortran_MODULE_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/mod
    Fortran_PREPROCESS ON
    FOLDER "GLF90W"
)

TARGET_INCLUDE_DIRECTORIES(glf90w PUBLIC "${CMAKE_CURRENT_BINARY_DIR}/mod")
TARGET_SOURCES(glf90w PRIVATE src/glf90w.F90 ${GLF90W_CONSTANTS_INC})

TARGET_LINK_LIBRARIES(glf90w PRIVATE glfw)

