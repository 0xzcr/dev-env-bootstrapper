import sys
import os

def main():
    print("--- App Smoke Test ---")
    print(f"Running on Python version: {sys.version}")
    
    # Check for installed dependency
    try:
        import requests
        print(f"Successfully imported 'requests' (v{requests.__version__})")
    except ImportError:
        print("Error: 'requests' not found!")
        sys.exit(1)

    # Check for .env
    if os.path.exists(".env"):
        print("Successfully found .env file!")
    else:
        print("Warning: .env file missing!")
        
    print("Everything looks good! Ready to rock. 🎸")

if __name__ == "__main__":
    main()
