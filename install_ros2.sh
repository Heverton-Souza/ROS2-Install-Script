#!/bin/bash

# ==============================================
# ROS 2 Installation Manager
# ==============================================

# Detect Ubuntu version
UBUNTU_VERSION=$(lsb_release -rs)
UBUNTU_CODENAME=$(lsb_release -cs)

echo "=== ROS 2 Installation Manager ==="
echo "Detected Ubuntu $UBUNTU_VERSION ($UBUNTU_CODENAME)"
echo ""

# Installation method
echo "Choose the installation method:"
echo "1) Docker"
echo "2) Direct on Ubuntu"
read -rp "Option (1 or 2): " INSTALL_TYPE

# ROS 2 distribution
echo ""
echo "Choose the ROS 2 distribution:"
echo "1) Foxy (Ubuntu 20.04 Focal)"
echo "2) Humble (Ubuntu 22.04 Jammy)"
echo "3) Iron (Ubuntu 22.04 Jammy)"
echo "4) Jazzy (Ubuntu 24.04 Noble)"
read -rp "Option (1-4): " ROS_DISTRO

case $ROS_DISTRO in
  1) DISTRO_NAME="foxy";  REQUIRED_UBUNTU="20.04"; UBUNTU_IMAGE="ubuntu:20.04" ;;
  2) DISTRO_NAME="humble"; REQUIRED_UBUNTU="22.04"; UBUNTU_IMAGE="ubuntu:22.04" ;;
  3) DISTRO_NAME="iron";   REQUIRED_UBUNTU="22.04"; UBUNTU_IMAGE="ubuntu:22.04" ;;
  4) DISTRO_NAME="jazzy";  REQUIRED_UBUNTU="24.04"; UBUNTU_IMAGE="ubuntu:24.04" ;;
  *) echo "Invalid option. Exiting."; exit 1 ;;
esac

# Ubuntu version validation (only for direct install)
if [ "$INSTALL_TYPE" -eq 2 ]; then
    if [ "$UBUNTU_VERSION" != "$REQUIRED_UBUNTU" ]; then
        echo "Error: ROS 2 $DISTRO_NAME requires Ubuntu $REQUIRED_UBUNTU."
        echo "You are using Ubuntu $UBUNTU_VERSION ($UBUNTU_CODENAME)."
        echo "Exiting..."
        exit 1
    fi
fi

# Installation type
echo ""
echo "Choose the installation type:"
echo "1) Base"
echo "2) Desktop"
read -rp "Option (1 or 2): " INSTALL_FLAVOR

case $INSTALL_FLAVOR in
  1) FLAVOR_NAME="base" ;;
  2) FLAVOR_NAME="desktop" ;;
  *) echo "Invalid option. Exiting."; exit 1 ;;
esac

# ==============================================
# Docker installation
# ==============================================
if [ "$INSTALL_TYPE" -eq 1 ]; then
    echo ""
    echo "=== Docker Installation ==="
    echo "Building image for ROS 2 $DISTRO_NAME ($FLAVOR_NAME)..."

    TEMPLATE_PATH="Docker/Dockerfile.template"
    DOCKERFILE="Docker/Dockerfile.generated"
    INSTALL_SCRIPT="install_ros2_${DISTRO_NAME}_${FLAVOR_NAME}.sh"

    # Generate Dockerfile from template
    cp "$TEMPLATE_PATH" "$DOCKERFILE"
    sed -i "s|UBUNTU_VERSION|${UBUNTU_IMAGE}|g" "$DOCKERFILE"
    sed -i "s|INSTALL_SCRIPT|${INSTALL_SCRIPT}|g" "$DOCKERFILE"

    # Build and run container
    docker build -t "ros2-${DISTRO_NAME}-${FLAVOR_NAME}" -f "$DOCKERFILE" "Docker/$DISTRO_NAME"
    docker run -it "ros2-${DISTRO_NAME}-${FLAVOR_NAME}"
    echo "DOCKER NAME: ros2-${DISTRO_NAME}-${FLAVOR_NAME}"

# ==============================================
# Direct installation
# ==============================================
else
    echo ""
    echo "=== Direct Installation on Ubuntu ==="
    echo "Running installation script for ROS 2 $DISTRO_NAME ($FLAVOR_NAME)..."

    SCRIPT_PATH="Scripts/$DISTRO_NAME/install_ros2_${DISTRO_NAME}_${FLAVOR_NAME}.sh"
    chmod +x "$SCRIPT_PATH"
    bash "$SCRIPT_PATH"
fi
