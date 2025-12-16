[33mcommit 2c56e83aa8d7e9f59f24ce1dce2e807035b534b1[m[33m ([m[1;36mHEAD -> [m[1;32mjazzy-devel[m[33m)[m
Author: Jelly <julianedberthartono@gmail.com>
Date:   Mon Dec 15 23:11:55 2025 +0800

    Ignore colcon build artifacts

[1mdiff --git a/.gitignore b/.gitignore[m
[1mnew file mode 100644[m
[1mindex 0000000..19a4f4e[m
[1m--- /dev/null[m
[1m+++ b/.gitignore[m
[36m@@ -0,0 +1,11 @@[m
[32m+[m[32m/build/[m
[32m+[m[32m/install/[m
[32m+[m[32m/log/[m
[32m+[m[32m**/.cmake/[m
[32m+[m[32m**/CMakeFiles/[m
[32m+[m[32m**/CMakeCache.txt[m
[32m+[m[32m**/*.o[m
[32m+[m[32m**/*.so[m
[32m+[m[32m**/__pycache__/[m
[32m+[m[32m**/*.pyc[m
[32m+[m
[1mdiff --git a/oculus_ros2/CMakeLists.txt b/oculus_ros2/CMakeLists.txt[m
[1mindex 9d17232..91f79aa 100644[m
[1m--- a/oculus_ros2/CMakeLists.txt[m
[1m+++ b/oculus_ros2/CMakeLists.txt[m
[36m@@ -23,7 +23,6 @@[m [mfind_package(rclpy REQUIRED)[m
 find_package(rcl_interfaces REQUIRED)[m
 find_package(std_msgs REQUIRED)[m
 find_package(sensor_msgs REQUIRED)[m
[31m-find_package(nav_msgs REQUIRED)[m
 find_package(oculus_interfaces REQUIRED)[m
 find_package(cv_bridge REQUIRED)[m
 find_package(OpenCV REQUIRED)[m
[36m@@ -44,7 +43,6 @@[m [mament_target_dependencies(oculus_sonar_node PUBLIC[m
     oculus_interfaces[m
     rcl_interfaces[m
     sensor_msgs[m
[31m-    nav_msgs[m
     OpenCV[m
     cv_bridge[m
 )[m
[1mdiff --git a/oculus_ros2/config/default.yaml b/oculus_ros2/config/default.yaml[m
[1mindex 7721901..da87e81 100644[m
[1m--- a/oculus_ros2/config/default.yaml[m
[1m+++ b/oculus_ros2/config/default.yaml[m
[36m@@ -1,8 +1,14 @@[m
 /oculus_sonar:[m
   ros__parameters:[m
     frame_id: "alpha_rise/fls" # Frame of reference for the ping messages. Default value is "sonar".[m
[31m-    odom_msg_parent_frame_id: "alpha_rise/world" # Frame of reference for Odom frame[m
[31m-    [m
[32m+[m
[32m+[m[32m    #Temperature safety[m
[32m+[m[32m    temperature_warn: 30.0[m
[32m+[m[32m    temperature_stop: 35.0[m
[32m+[m
[32m+[m[32m    #Disable-Enable features[m
[32m+[m[32m    run: true[m
[32m+[m
     frequency_mode: 2 # Sonar beam frequency mode. Default value is 2.[m
     # 1: Low frequency (1.2MHz, wide aperture).[m
     # 2: High frequency (2.1MHz, narrow aperture).[m
[36m@@ -30,8 +36,3 @@[m
     sound_speed: 0.0 # Sound speed (in m/s, set to 0 for it to be calculated using salinity), min=1400.0, max=1600.0. Default value is 0.0.[m
     use_salinity: True # Use salinity to calculate sound_speed. Default value is True.[m
     salinity: 0.0 # Salinity (in parts per thousand (ppt,ppm,g/kg), used to calculate sound speed if needed), min=0.0, max=100. Default value is 0.0.[m
[31m-[m
[31m-    # Fluid Density (kg/m^3); fresh: 997.0474; seawater: 1023.6[m
[31m-    fluid_density: 1023.6[m
[31m-    # covariance value for depth measurement from pressure sensor[m
[31m-    z_covariance: 0.2[m
\ No newline at end of file[m
[1mdiff --git a/oculus_ros2/include/oculus_ros2/oculus_sonar_node.hpp b/oculus_ros2/include/oculus_ros2/oculus_sonar_node.hpp[m
[1mindex fdc9357..5f7d223 100644[m
[1m--- a/oculus_ros2/include/oculus_ros2/oculus_sonar_node.hpp[m
[1m+++ b/oculus_ros2/include/oculus_ros2/oculus_sonar_node.hpp[m
[36m@@ -52,7 +52,6 @@[m
 #include <rclcpp/rclcpp.hpp>[m
 #include <sensor_msgs/msg/fluid_pressure.hpp>[m
 #include <sensor_msgs/msg/temperature.hpp>[m
[31m-#include <nav_msgs/msg/odometry.hpp>[m
 [m
 struct SonarParameters {[m
   int frequency_mode;[m
[36m@@ -80,7 +79,8 @@[m [mconst int NBEAMS = 0x40;  // bit 6: enable 512 beams[m
 }  // namespace flagByte[m
 [m
 namespace params {[m
[31m-[m
[32m+[m[32mconst double TEMPERATURE_WARN_DEFAULT_VALUE = 30.;[m
[32m+[m[32mconst double TEMPERATURE_STOP_DEFAULT_VALUE = 35.;[m
 const bool RUN_MODE_DEFAULT_VALUE = false;[m
 [m
 struct BoolParam {[m
[36m@@ -168,16 +168,13 @@[m [mprivate:[m
 [m
   SonarViewer sonar_viewer_;[m
   const std::string frame_id_;[m
[31m-  const std::string odom_msg_parent_frame_id_;[m
[31m-  float fluid_density_;[m
[31m-  float z_covariance_;[m
[31m-  float ACCL_GRAVITY = 9.80665;[m
[32m+[m[32m  const double temperature_warn_limit_;[m
[32m+[m[32m  const double temperature_stop_limit_;[m
 [m
   rclcpp::Publisher<oculus_interfaces::msg::OculusStatus>::SharedPtr status_publisher_{nullptr};[m
   rclcpp::Publisher<oculus_interfaces::msg::Ping>::SharedPtr ping_publisher_{nullptr};[m
   rclcpp::Publisher<sensor_msgs::msg::Temperature>::SharedPtr temperature_publisher_{nullptr};[m
   rclcpp::Publisher<sensor_msgs::msg::FluidPressure>::SharedPtr pressure_publisher_{nullptr};[m
[31m-  rclcpp::Publisher<nav_msgs::msg::Odometry>::SharedPtr depth_odom_publisher_{nullptr};[m
 [m
   rclcpp::node_interfaces::OnSetParametersCallbackHandle::SharedPtr param_cb_{nullptr};[m
 [m
[36m@@ -203,6 +200,7 @@[m [mprivate:[m
   void publishStatus(const OculusStatusMsg& status);[m
   void publishPing(const oculus::PingMessage::ConstPtr& pingMetadata);[m
   void handleDummy();[m
[32m+[m[41m  [m
 };[m
 [m
 template <class T>[m
[1mdiff --git a/oculus_ros2/package.xml b/oculus_ros2/package.xml[m
[1mindex 0ef76a4..0d68f64 100644[m
[1m--- a/oculus_ros2/package.xml[m
[1m+++ b/oculus_ros2/package.xml[m
[36m@@ -15,7 +15,6 @@[m
   <depend> rcl_interfaces </depend>[m
   <depend> std_msgs </depend>[m
   <depend> sensor_msgs </depend>[m
[31m-  <depend> nav_msgs </depend>[m
   <depend> oculus_driver </depend>[m
   <depend> oculus_interfaces </depend>[m
   <depend> cv_bridge </depend>[m
[1mdiff --git a/oculus_ros2/src/oculus_sonar_node.cpp b/oculus_ros2/src/oculus_sonar_node.cpp[m
[1mindex 4fea1f5..a2d934d 100644[m
[1m--- a/oculus_ros2/src/oculus_sonar_node.cpp[m
[1m+++ b/oculus_ros2/src/oculus_sonar_node.cpp[m
[36m@@ -41,16 +41,14 @@[m [mOculusSonarNode::OculusSonarNode()[m
     is_running_(this->declare_parameter<bool>("run",true)),[m
     sonar_viewer_(static_cast<rclcpp::Node*>(this)),[m
     frame_id_(this->declare_parameter<std::string>("frame_id", "sonar")),[m
[31m-    odom_msg_parent_frame_id_(this->declare_parameter<std::string>("odom_msg_parent_frame_id", "world")),[m
[31m-    fluid_density_(this->declare_parameter<float>("fluid_density", 997.0474)),[m
[31m-    z_covariance_(this->declare_parameter<float>("z_covariance", 0.2))[m
[32m+[m[32m    temperature_warn_limit_(this->declare_parameter<double>("temperature_warn", params::TEMPERATURE_WARN_DEFAULT_VALUE)),[m
[32m+[m[32m    temperature_stop_limit_(this->declare_parameter<double>("temperature_stop", params::TEMPERATURE_STOP_DEFAULT_VALUE))[m
 [m
  {[m
   this->status_publisher_ = this->create_publisher<oculus_interfaces::msg::OculusStatus>("oculus/status", 1);[m
   this->ping_publisher_ = this->create_publisher<oculus_interfaces::msg::Ping>("oculus/ping", 1);[m
   this->temperature_publisher_ = this->create_publisher<sensor_msgs::msg::Temperature>("oculus/temperature", 1);[m
   this->pressure_publisher_ = this->create_publisher<sensor_msgs::msg::FluidPressure>("oculus/pressure", 1);[m
[31m-  this->depth_odom_publisher_ = this->create_publisher<nav_msgs::msg::Odometry>("oculus/depth/odometry", 1);[m
 [m
   this->sonar_driver_ = std::make_shared<SonarDriver>(this->io_service_.io_service());[m
   this->io_service_.start();[m
[36m@@ -111,12 +109,45 @@[m [mOculusSonarNode::OculusSonarNode()[m
 [m
   this->sonar_driver_->add_status_callback(std::bind(&OculusSonarNode::publishStatus, this, std::placeholders::_1));[m
   this->sonar_driver_->add_ping_callback(std::bind(&OculusSonarNode::publishPing, this, std::placeholders::_1));[m
[32m+[m[32m    // callback on dummy messages to reactivate the pings as needed[m
[32m+[m[32m  this->sonar_driver_->add_dummy_callback(std::bind(&OculusSonarNode::handleDummy, this));[m
[32m+[m
 }[m
 [m
 OculusSonarNode::~OculusSonarNode() {[m
   this->io_service_.stop();[m
 }[m
 [m
[32m+[m[32mvoid OculusSonarNode::checkOverheating(const double& new_temperature) {[m
[32m+[m[32m  is_overheating_ = new_temperature >= temperature_stop_limit_;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mvoid OculusSonarNode::enableRunMode() {[m
[32m+[m[32m  this->sonar_driver_->resume();  // Quitting sonar standby mode[m
[32m+[m[32m  this->set_parameter(rclcpp::Parameter("run", true));  // Important to set before is_running_[m
[32m+[m[32m  is_running_ = true;  // Important to set after "run" ros parameter[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mvoid OculusSonarNode::disableRunMode() {[m
[32m+[m[32m  this->sonar_driver_->standby();  // Going in sonar standby mode[m
[32m+[m[32m  this->set_parameter(rclcpp::Parameter("run", false));  // Important to set before is_running_[m
[32m+[m[32m  is_running_ = false;  // Important to set after "run" ros parameter[m
[32m+[m[32m  RCLCPP_INFO(this->get_logger(), "Going to standby mode");[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mint OculusSonarNode::get_subscription_count() const {[m
[32m+[m[32m  return this->ping_publisher_->get_subscription_count() + sonar_viewer_.image_publisher_->get_subscription_count();[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mvoid OculusSonarNode::handleDummy() {[m
[32m+[m[32m  if (is_running_ && get_subscription_count() > 0 && !is_overheating_ && currentSonarParameters_.ping_rate != pingRateStandby) {[m
[32m+[m[32m    RCLCPP_INFO(this->get_logger(), "Exiting standby mode");[m
[32m+[m[32m    enableRunMode();[m
[32m+[m[32m  }[m
[32m+[m[32m}[m
[32m+[m
[32m+[m
[32m+[m
 void OculusSonarNode::setMinimalFlags(uint8_t& flags) const {[m
   flags |= flagByte::RANGE_AS_METERS  // always in meters[m
          | flagByte::SEND_GAINS  // force send gain to true this[m
[36m@@ -158,30 +189,23 @@[m [mvoid OculusSonarNode::publishStatus(const OculusStatusMsg& status) {[m
   oculus::toMsg(msg, status);[m
   this->status_publisher_->publish(msg);[m
 [m
[31m-  sensor_msgs::msg::Temperature temperature_ros_msg;[m
[31m-  temperature_ros_msg.header.frame_id = frame_id_;[m
[31m-  temperature_ros_msg.header.stamp = this->now();[m
[31m-  temperature_ros_msg.temperature = status.temperature6;  // Measurement of the Temperature in Degrees Celsius[m
[31m-  temperature_ros_msg.variance = 0;  // 0 is interpreted as variance unknown[m
[31m-  this->temperature_publisher_->publish(temperature_ros_msg);[m
[31m-[m
[31m-  sensor_msgs::msg::FluidPressure pressure_ros_msg;[m
[31m-  pressure_ros_msg.header.frame_id = frame_id_;[m
[31m-  pressure_ros_msg.header.stamp = this->now();[m
[31m-  pressure_ros_msg.fluid_pressure = status.pressure;  // Pressure reading in Pascals.[m
[31m-  pressure_ros_msg.variance = 0;  // 0 is interpreted as variance unknown[m
[31m-  this->pressure_publisher_->publish(pressure_ros_msg);[m
[32m+[m[32m  if (!is_running_) {[m
[32m+[m[32m    checkOverheating(status.temperature6);[m
[32m+[m[32m    sensor_msgs::msg::Temperature temperature_ros_msg;[m
[32m+[m[32m    temperature_ros_msg.header.frame_id = frame_id_;[m
[32m+[m[32m    temperature_ros_msg.header.stamp = this->now();[m
[32m+[m[32m    temperature_ros_msg.temperature = status.temperature6;  // Measurement of the Temperature in Degrees Celsius[m
[32m+[m[32m    temperature_ros_msg.variance = 0;  // 0 is interpreted as variance unknown[m
[32m+[m[32m    this->temperature_publisher_->publish(temperature_ros_msg);[m
[32m+[m
[32m+[m[32m    sensor_msgs::msg::FluidPressure pressure_ros_msg;[m
[32m+[m[32m    pressure_ros_msg.header.frame_id = frame_id_;[m
[32m+[m[32m    pressure_ros_msg.header.stamp = this->now();[m
[32m+[m[32m    pressure_ros_msg.fluid_pressure = status.pressure;  // Pressure reading in Pascals.[m
[32m+[m[32m    pressure_ros_msg.variance = 0;  // 0 is interpreted as variance unknown[m
[32m+[m[32m    this->pressure_publisher_->publish(pressure_ros_msg);[m
[32m+[m[32m  }[m
 [m
[31m-  nav_msgs::msg::Odometry odom_ros_msg;[m
[31m-  odom_ros_msg.header.frame_id = odom_msg_parent_frame_id_;[m
[31m-  odom_ros_msg.header.stamp = this->now();[m
[31m-  odom_ros_msg.child_frame_id = frame_id_;[m
[31m-  odom_ros_msg.pose.pose.position.x = 0.0;[m
[31m-  odom_ros_msg.pose.pose.position.y = 0.0;[m
[31m-  float depth = (status.pressure-101300) / (fluid_density_ * ACCL_GRAVITY); //P = rho*g*h - P0[m
[31m-  odom_ros_msg.pose.pose.position.z = depth;[m
[31m-  odom_ros_msg.pose.covariance [14] = z_covariance_;[m
[31m-  this->depth_odom_publisher_->publish(odom_ros_msg);[m
 }[m
 [m
 void OculusSonarNode::updateRosConfig() {[m
[36m@@ -205,6 +229,27 @@[m [mvoid OculusSonarNode::updateRosConfig() {[m
 [m
 [m
 void OculusSonarNode::publishPing(const oculus::PingMessage::ConstPtr& ping) {[m
[32m+[m[32m  checkOverheating(ping->temperature());[m
[32m+[m[32m  if (!is_running_) {[m
[32m+[m[32m    disableRunMode();[m
[32m+[m[32m  } else if (get_subscription_count() == 0) {[m
[32m+[m[32m    RCLCPP_INFO(this->get_logger(), "There is no subscriber nor to ping topic neither to image topic.");[m
[32m+[m[32m    disableRunMode();[m
[32m+[m[32m  } else if (currentSonarParameters_.ping_rate == pingRateStandby) {[m
[32m+[m[32m    RCLCPP_INFO_STREAM(this->get_logger(), "ping_rate mode is seted to " << pingRateStandby << ".");[m
[32m+[m[32m    disableRunMode();[m
[32m+[m[32m  } else if (is_overheating_) {[m
[32m+[m[32m    RCLCPP_FATAL_STREAM(this->get_logger(), "Temperature of sonar is to high ("[m
[32m+[m[32m                                                << ping->temperature()[m
[32m+[m[32m                                                << "°C). Make sur the sonar is underwatter. Security limit set at "[m
[32m+[m[32m                                                << temperature_stop_limit_ << "°C");[m
[32m+[m[32m    disableRunMode();[m
[32m+[m[32m  } else if (ping->temperature() >= temperature_warn_limit_) {[m
[32m+[m[32m    RCLCPP_WARN_STREAM(this->get_logger(), "Temperature of sonar is to high ("[m
[32m+[m[32m                                               << ping->temperature()[m
[32m+[m[32m                                               << "°C). Make sur the sonar is underwatter. Security limit set at "[m
[32m+[m[32m                                               << temperature_stop_limit_ << "°C");[m
[32m+[m[32m  }[m
 [m
   // Update current config with ping information[m
   currentSonarParameters_.frequency_mode = ping->master_mode();[m
[36m@@ -230,16 +275,6 @@[m [mvoid OculusSonarNode::publishPing(const oculus::PingMessage::ConstPtr& ping) {[m
   pressure_ros_msg.variance = 0;  // 0 is interpreted as variance unknown[m
   this->pressure_publisher_->publish(pressure_ros_msg);[m
 [m
[31m-  nav_msgs::msg::Odometry odom_ros_msg;[m
[31m-  odom_ros_msg.header.frame_id = odom_msg_parent_frame_id_;[m
[31m-  odom_ros_msg.header.stamp = this->now();[m
[31m-  odom_ros_msg.child_frame_id = frame_id_;[m
[31m-  odom_ros_msg.pose.pose.position.x = 0.0;[m
[31m-  odom_ros_msg.pose.pose.position.y = 0.0;[m
[31m-  float depth = (msg.pressure-101300) / (fluid_density_ * ACCL_GRAVITY); //P = rho*g*h - P0[m
[31m-  odom_ros_msg.pose.pose.position.z = depth;[m
[31m-  odom_ros_msg.pose.covariance [14] = z_covariance_;[m
[31m-  this->depth_odom_publisher_->publish(odom_ros_msg);[m
   // TODO(hugoyvrn, publish bearings)[m
 [m
   // ping : OculusMsg. msg : ROS custom msg.[m
[36m@@ -419,16 +454,29 @@[m [mrcl_interfaces::msg::SetParametersResult OculusSonarNode::setConfigCallback(cons[m
   result.reason = "";[m
 [m
   for (const rclcpp::Parameter& param : parameters) {[m
[31m-    if (param.get_name() == "run") {[m
[32m+[m[32m        if (param.get_name() == "run") {[m
       if (!is_running_ || param.as_bool()) {[m
[31m-        if (currentSonarParameters_.ping_rate == pingRateStandby) {[m
[32m+[m[32m        if (get_subscription_count() == 0 || is_overheating_ || currentSonarParameters_.ping_rate == pingRateStandby) {[m
           result.successful = false;[m
[31m-          result.reason += " ping_rate mode is seted to " + std::to_string(pingRateStandby) + ".";[m
[32m+[m[32m          result.reason = "The condition to go in run mode are not meeted.";[m
[32m+[m[32m          if (get_subscription_count() == 0) {[m
[32m+[m[32m            result.reason += " There is no subscriber nor to ping topic neither to image topic.";[m
[32m+[m[32m          }[m
[32m+[m[32m          if (is_overheating_) {[m
[32m+[m[32m            result.reason +=[m
[32m+[m[32m                " Temperature of sonar is to high."[m
[32m+[m[32m                " Make sur the sonar is underwatter. Security limit set at " +[m
[32m+[m[32m                std::to_string(temperature_stop_limit_) + "°C";[m
[32m+[m[32m          }[m
[32m+[m[32m          if (currentSonarParameters_.ping_rate == pingRateStandby) {[m
[32m+[m[32m            result.reason += " ping_rate mode is seted to " + std::to_string(pingRateStandby) + ".";[m
[32m+[m[32m          }[m
           return result;[m
         }[m
       }[m
       is_running_ = param.as_bool();[m
 [m
[32m+[m
     } else if (std::find(dynamic_parameters_names_.begin(), dynamic_parameters_names_.end(), param.get_name()) !=[m
                dynamic_parameters_names_.end()) {[m
       // QUICK FIX TODO(hugoyvrn, gain_assist not working, to fix)[m
[36m@@ -454,4 +502,4 @@[m [mint main(int argc, char* argv[]) {[m
   rclcpp::spin(std::make_shared<OculusSonarNode>());  // force to monothread[m
   rclcpp::shutdown();[m
   return 0;[m
[31m-}[m
[32m+[m[32m}[m
\ No newline at end of file[m
