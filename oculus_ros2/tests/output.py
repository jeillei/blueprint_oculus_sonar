# test_basic_runtime.py
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Temperature

class TempTest(Node):
    def __init__(self):
        super().__init__('temp_test')
        self.sub = self.create_subscription(
            Temperature,
            '/oculus/temperature',
            self.cb,
            10
        )

    def cb(self, msg):
        self.get_logger().info(f"Temperature OK: {msg.temperature:.2f} C")
        rclpy.shutdown()

def main():
    rclpy.init()
    rclpy.spin(TempTest())

if __name__ == '__main__':
    main()
