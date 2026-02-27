#!/bin/bash

# Define the name of the virtual environment
VENV_NAME="venv_hailo_rpi5_examples"
REQUIRED_TAPPAS_VERSION="3.28.2"
SYSTEM_PYTHON="/usr/bin/python3"

# Function to check if the script is being sourced
is_sourced() {
    [[ "${BASH_SOURCE[0]}" != "$0" ]]
}

# Only proceed if the script is being sourced
if is_sourced; then
    echo "Setting up the environment..."
    if [ ! -x "$SYSTEM_PYTHON" ]; then
        SYSTEM_PYTHON="$(command -v python3)"
    fi

    TAPPAS_VERSION=$(pkg-config --modversion hailo-tappas-core)

    # Get the TAPPAS_VERSION
    TAPPAS_VERSION=$(echo "$TAPPAS_VERSION")

    # Check if TAPPAS_VERSION is REQUIRED_TAPPAS_VERSION
    if [ "$TAPPAS_VERSION" == "$REQUIRED_TAPPAS_VERSION" ]; then
        echo "TAPPAS_VERSION is ${TAPPAS_VERSION}. Proceeding..."
    else
        echo "TAPPAS_VERSION is not the required version ${REQUIRED_TAPPAS_VERSION}."
    fi
    
    # Get the directory of the current script
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

    # Check if we are in the defined virtual environment
    if [[ "$VIRTUAL_ENV" == *"$VENV_NAME"* ]]; then
        echo "You are in the $VENV_NAME virtual environment."
    else
        echo "You are not in the $VENV_NAME virtual environment."

        # Check if the virtual environment exists in the same directory as the script
        if [ -d "$SCRIPT_DIR/$VENV_NAME" ]; then
            echo "Virtual environment exists. Activating..."
            source "$SCRIPT_DIR/$VENV_NAME/bin/activate"
        else
            echo "Virtual environment does not exist. Creating and activating..."
            "$SYSTEM_PYTHON" -m venv --system-site-packages "$SCRIPT_DIR/$VENV_NAME"
            source "$SCRIPT_DIR/$VENV_NAME/bin/activate"
        fi
    fi

    if ! python3 -c "import gi" >/dev/null 2>&1; then
        echo "PyGObject (gi) is missing in the active virtual environment. Recreating venv with $SYSTEM_PYTHON..."
        deactivate >/dev/null 2>&1 || true
        "$SYSTEM_PYTHON" -m venv --clear --system-site-packages "$SCRIPT_DIR/$VENV_NAME" || return 1
        source "$SCRIPT_DIR/$VENV_NAME/bin/activate"
    fi

    if ! python3 -c "import gi" >/dev/null 2>&1; then
        echo "Failed to import gi after recreating the virtual environment."
        echo "Install system packages and retry: sudo apt install python3-gi gir1.2-gstreamer-1.0"
        return 1
    fi

    TAPPAS_POST_PROC_DIR=$(pkg-config --variable=tappas_postproc_lib_dir hailo-tappas-core)
    export TAPPAS_POST_PROC_DIR
    echo "TAPPAS_POST_PROC_DIR set to $TAPPAS_POST_PROC_DIR"

else
    echo "This script needs to be sourced to correctly set up the environment. Please run '. $(basename "$0")' instead of executing it."
fi
