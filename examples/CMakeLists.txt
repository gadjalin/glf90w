# --- GLF90W example programs
SET(GLF90W_EXAMPLES
    simple_window
    events
    joysticks
    icon
    cursor
    gamma
)

FOREACH(EXAMPLE ${GLF90W_EXAMPLES})
    # Prefixed target names to avoid clashes in parent projects
    ADD_EXECUTABLE(glf90w_${EXAMPLE} ${EXAMPLE}.F90)
    TARGET_LINK_LIBRARIES(glf90w_${EXAMPLE} PRIVATE glf90w)
    SET_TARGET_PROPERTIES(glf90w_${EXAMPLE} PROPERTIES
        OUTPUT_NAME ${EXAMPLE}
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}"
        FOLDER "GLF90W/Examples"
    )
ENDFOREACH()
