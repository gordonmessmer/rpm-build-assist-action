FROM fedora:latest

# Install mock, mock-scm, and other required packages
RUN dnf install -y \
    mock \
    mock-scm \
    git \
    rpm-build \
    python3 \
    python3-pyyaml \
    && dnf clean all

# Create a mock user and add to mock group
RUN useradd -m -G mock mockbuild

COPY rpm-build-assist /rpm-build-assist
RUN chmod +x /rpm-build-assist
# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
