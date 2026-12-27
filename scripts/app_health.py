import sys
import urllib.request
import urllib.error

if len(sys.argv) != 2:
    print("Usage: python3 scripts/app_health.py URL")
    sys.exit(2)

url = sys.argv[1]

try:
    request = urllib.request.Request(url, method="GET")
    with urllib.request.urlopen(request, timeout=5) as response:
        code = response.status
        if 200 <= code < 400:
            print(f"UP - HTTP {code} - {url}")
            sys.exit(0)
        print(f"DOWN - HTTP {code} - {url}")
        sys.exit(1)
except (urllib.error.URLError, TimeoutError, ValueError) as error:
    print(f"DOWN - {url} - {error}")
    sys.exit(1)