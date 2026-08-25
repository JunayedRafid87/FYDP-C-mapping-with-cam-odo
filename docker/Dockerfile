FROM osrf/ros:humble-desktop

# Match the rover's middleware exactly (rover uses CycloneDDS on Humble).
ENV RMW_IMPLEMENTATION=rmw_cyclonedds_cpp

# Deps the workspace pulls in that aren't already in the desktop image.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ros-humble-rmw-cyclonedds-cpp \
        ros-humble-cartographer-ros \
        ros-humble-laser-geometry \
        ros-humble-robot-state-publisher \
        ros-humble-rplidar-ros \
        ros-humble-sensor-msgs-py \
        ros-humble-tf2-sensor-msgs \
        python3-serial \
        python3-colcon-common-extensions \
        python3-pip \
    && rm -rf /var/lib/apt/lists/*

# open3d + numpy for the 3D map accumulator (no reliable apt package on 22.04).
RUN pip3 install --no-cache-dir "numpy<2" open3d

WORKDIR /ws
CMD ["bash"]
