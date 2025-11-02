#!/usr/bin/env python3
"""
Test script to find the correct camera streaming URL.
Run this to identify which endpoint is active on your camera.
"""

import requests
import sys

CAMERA_IP = "192.168.1.254"

# Common camera streaming endpoints
ENDPOINTS = [
    # MJPEG endpoints
    
    f"http://{CAMERA_IP}:8080/video",
    f"http://{CAMERA_IP}:8080/stream",
    f"http://{CAMERA_IP}:8080/mjpg",
    f"http://{CAMERA_IP}:8192/stream",
    f"http://{CAMERA_IP}:8888/stream",
    f"http://{CAMERA_IP}/video.cgi",
    f"http://{CAMERA_IP}/mjpeg.cgi",
    f"http://{CAMERA_IP}/stream",
    f"http://{CAMERA_IP}/mjpeg",
    # Alternative endpoints
    f"http://{CAMERA_IP}:80/cgi-bin/snapshot",
    f"http://{CAMERA_IP}:8000/stream",
    f"http://{CAMERA_IP}:8001/stream",
    # Some cameras use auth-based endpoints
    f"http://{CAMERA_IP}/cgi-bin/view/param?action=list",
]

def test_endpoint(url):
    """Test if an endpoint is reachable"""
    try:
        response = requests.head(url, timeout=2)
        return response.status_code < 500
    except requests.exceptions.Timeout:
        return False
    except requests.exceptions.ConnectionError:
        return False
    except Exception:
        return False

def main():
    print(f"🔍 Testing camera at {CAMERA_IP}...\n")
    
    working_endpoints = []
    
    for endpoint in ENDPOINTS:
        sys.stdout.write(f"Testing: {endpoint:<60}")
        sys.stdout.flush()
        
        if test_endpoint(endpoint):
            print(" ✅ ACTIVE")
            working_endpoints.append(endpoint)
        else:
            print(" ❌")
    
    print("\n" + "="*70)
    
    if working_endpoints:
        print(f"\n✅ Found {len(working_endpoints)} active endpoint(s):\n")
        for i, ep in enumerate(working_endpoints, 1):
            print(f"  {i}. {ep}")
        print("\n💡 Update the mjpegUrl in live_view_page.dart with one of these URLs:")
        print(f"\n  mjpegUrl = '{working_endpoints[0]}';")
    else:
        print("\n❌ No active streaming endpoints found.")
        print("Your camera may not be streaming, or requires authentication.")
        print("\n💡 Try these alternatives:")
        print("  1. Check camera IP address is correct: 192.168.1.254")
        print("  2. Verify camera is powered on and connected to network")
        print("  3. Check camera documentation for streaming URL")
        print("  4. Try accessing camera in web browser: http://192.168.1.254")
        print("  5. Check if camera requires username/password")

if __name__ == "__main__":
    main()
