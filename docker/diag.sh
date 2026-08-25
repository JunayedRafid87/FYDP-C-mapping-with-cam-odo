#!/usr/bin/env bash
source /opt/ros/humble/setup.bash
export RCUTILS_LOGGING_SEVERITY=ERROR
echo "=== publisher counts ==="
for t in /scan /tf /tf_static /imu/data /scan_state /moving /robot_description; do
  pc=$(ros2 topic info "$t" 2>/dev/null | grep Publisher)
  printf "%-18s %s\n" "$t" "${pc:-<topic absent>}"
done
echo "=== TF echoes ==="
echo "[base_link_stabilized -> laser]"; timeout 4 ros2 run tf2_ros tf2_echo base_link_stabilized laser 2>/dev/null | head -3
echo "[base_link -> base_link_stabilized]"; timeout 4 ros2 run tf2_ros tf2_echo base_link base_link_stabilized 2>/dev/null | head -3
echo "[odom -> base_link]"; timeout 4 ros2 run tf2_ros tf2_echo odom base_link 2>/dev/null | head -3
