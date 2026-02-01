#!/bin/bash

# Input parameters from GitHub Action
REPO_NAME="${INPUT_REPO_NAME}"
BRANCH="${INPUT_BRANCH}"
EXTRACT_ARTIFACTS="${INPUT_EXTRACT_ARTIFACTS:-true}"

# Auto-detect repository name if not provided
if [ -z "$REPO_NAME" ]; then
    if [ -n "$GITHUB_REPOSITORY" ]; then
        # Extract repo name from owner/repo format
        REPO_NAME="${GITHUB_REPOSITORY##*/}"
        echo "Auto-detected repository name: $REPO_NAME"
    else
        echo "Error: repo-name could not be determined automatically"
        exit 1
    fi
fi

# Auto-detect branch if not provided
if [ -z "$BRANCH" ]; then
    if [ -n "$GITHUB_REF_NAME" ]; then
        BRANCH="${GITHUB_REF_NAME}"
        echo "Auto-detected branch: $BRANCH"
    else
        echo "Error: branch could not be determined automatically"
        exit 1
    fi
fi

echo "=========================================="
echo "Mock Build Configuration"
echo "=========================================="
echo "Repository: $REPO_NAME"
echo "Branch: $BRANCH"
echo "Result Directory: $RESULT_DIR"
echo "=========================================="

# Execute mock command
test -f .rpm-build-assist/build-assist.yaml
if [ $? -ne 0 ]; then
    echo "Build requires .rpm-build-assist/build-assist.yaml configuration file"
    exit 1
fi

cd .rpm-build-assist
/rpm-build-assist --localrepo "${RESULT_DIR}"

# Check if build succeeded
if [ $? -eq 0 ]; then
    echo "=========================================="
    echo "Mock build completed successfully!"
    echo "Results are in: $RESULT_DIR"
    echo "=========================================="

    # List the results
    if [ -d "$RESULT_DIR" ]; then
        echo "Build artifacts:"
        ls -lh "$RESULT_DIR"
    fi
else
    echo "=========================================="
    echo "Mock build failed!"
    echo "=========================================="
    exit 1
fi

echo "result-dir=$RESULT_DIR" >> "$RESULT_DIR/github_output"
