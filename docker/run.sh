#!/usr/bin/env bash
# Humble container runner for the Jazzy laptop, so it can talk to the Humble rover.
# Usage:
#   ./run.sh build      # (re)build the fypd_humble image
#   ./run.sh ws         # colcon build the workspace INSIDE the container (into build_humble/)
#   ./run.sh launch     # build ws if needed, then ros2 launch fypd_cv2 laptop_launch.py
#   ./run.sh shell      # drop into an interactive Humble shell in the mounted ws
set -euo pipefail

WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"   # .../ros2_ws
IMAGE=fypd_humble
DOMAIN="${ROS_DOMAIN_ID:-0}"                             # must match the rover

docker_run() {
  # Allow the container's X clients (RViz) to reach the host display.
  xhost +local:root >/dev/null 2>&1 || true
  docker run --rm -it \
    --network host --ipc host --pid host \
    -e RMW_IMPLEMENTATION=rmw_cyclonedds_cpp \
    -e ROS_DOMAIN_ID="$DOMAIN" \
    -e DISPLAY="${DISPLAY:-:0}" \
    -e QT_X11_NO_MITSHM=1 \
    -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
    -v "$WS":/ws \
    "$IMAGE" bash -lc "$1"
}

case "${1:-launch}" in
  build)
    docker build -t "$IMAGE" "$WS/docker"
    ;;
  ws)
    docker_run "source /opt/ros/humble/setup.bash && cd /ws && \
      colcon build --symlink-install --build-base build_humble --install-base install_humble"
    ;;
  launch)
    docker_run "source /opt/ros/humble/setup.bash && cd /ws && \
      { [ -f install_humble/setup.bash ] || colcon build --symlink-install --build-base build_humble --install-base install_humble; } && \
      source install_humble/setup.bash && \
      ros2 launch fypd_cv2 laptop_launch.py"
    ;;
  shell)
    docker_run "source /opt/ros/humble/setup.bash && \
      [ -f /ws/install_humble/setup.bash ] && source /ws/install_humble/setup.bash; cd /ws; exec bash"
    ;;
  *)
    echo "usage: $0 {build|ws|launch|shell}"; exit 1;;
esac
