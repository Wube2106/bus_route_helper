"""Check environment wiring without displaying configuration keys or secrets."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
firebase = json.loads((ROOT / "firebase.json").read_text())
dev = json.loads((ROOT / "android/app/src/development/google-services.json").read_text())
prod = json.loads((ROOT / "android/app/google-services.json").read_text())
gradle = (ROOT / "android/app/build.gradle.kts").read_text()
flutter = (ROOT / "lib/core/config/firebase_environment.dart").read_text()

assert firebase["firestore"]["rules"] == "firestore.rules"
assert firebase["emulators"]["auth"]["port"] == 19099
assert firebase["emulators"]["firestore"]["port"] == 18080
assert dev["project_info"]["project_id"] == "demo-bus-route-helper"
assert prod["project_info"]["project_id"] == "bus-route-helper"
assert dev["client"][0]["client_info"]["android_client_info"]["package_name"] == "com.example.bus_route_helper.development"
assert any(c["client_info"]["android_client_info"]["package_name"] == "com.example.bus_route_helper" for c in prod["client"])
assert 'create("development")' in gradle and 'create("production")' in gradle
assert "18080" in flutter and "19099" in flutter
print("Environment configuration checks passed.")
