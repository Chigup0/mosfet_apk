import socket
import time

def connect_to_nt9666x():
    # Server configuration
    SERVER_IP = "192.168.1.254"
    PORT = 3333
    
    # Create socket
    client_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    
    try:
        # Connect to server
        print(f"Connecting to {SERVER_IP}:{PORT}...")
        client_socket.connect((SERVER_IP, PORT))
        print("Connected successfully!")
        
        # Set timeout for receiving data (optional)
        client_socket.settimeout(1.0)
        
        # Listen for notifications
        while True:
            try:
                # Receive data from server
                data = client_socket.recv(1024)
                if data:
                    print(f"Received notification: {data.decode('utf-8')}")
                else:
                    # No data received, connection might be closed
                    print("No data received, connection may be closed")
                    break
                    
            except socket.timeout:
                # Timeout occurred, continue listening
                continue
            except KeyboardInterrupt:
                print("\nDisconnecting...")
                break
            except Exception as e:
                print(f"Error receiving data: {e}")
                break
                
    except ConnectionRefusedError:
        print("Connection refused. Make sure the server is running and the IP/port are correct.")
    except Exception as e:
        print(f"Connection error: {e}")
    finally:
        # Close socket
        client_socket.close()
        print("Socket closed")

if __name__ == "__main__":
    connect_to_nt9666x()