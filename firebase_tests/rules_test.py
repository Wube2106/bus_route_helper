"""Live emulator-only Firestore rules tests. Never connects to production."""
import os
import unittest
import uuid

import httpx

PROJECT = "demo-bus-route-helper"


class RulesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        auth = os.environ.get("FIREBASE_AUTH_EMULATOR_HOST")
        store = os.environ.get("FIRESTORE_EMULATOR_HOST")
        if not auth or not store:
            raise RuntimeError("Run through firebase emulators:exec.")
        cls.client = httpx.Client(timeout=15)
        cls.addClassCleanup(cls.client.close)
        cls.base = f"http://{store}/v1/projects/{PROJECT}/databases/(default)/documents"

        def create_user():
            response = cls.client.post(
                f"http://{auth}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key",
                json={"email": f"{uuid.uuid4().hex}@example.test",
                      "password": "test-password-123", "returnSecureToken": True},
            )
            response.raise_for_status()
            data = response.json()
            return data["localId"], {"Authorization": f"Bearer {data['idToken']}"}

        cls.owner, cls.owner_headers = create_user()
        cls.other, cls.other_headers = create_user()

    def test_owner_and_isolation(self):
        url = f"{self.base}/users/{self.owner}/saved_routes/test-route"
        data = {"fields": {
            "routeId": {"stringValue": "anbessa_gtfs_10466290"},
            "boardStopId": {"stringValue": "node/7080440208"},
            "alightStopId": {"stringValue": "node/7080440203"},
            "createdAt": {"timestampValue": "2026-01-01T00:00:00Z"},
        }}
        self.assertEqual(self.client.patch(url, json=data).status_code, 403)
        self.assertEqual(self.client.patch(url, headers=self.other_headers, json=data).status_code, 403)
        self.assertEqual(self.client.patch(url, headers=self.owner_headers, json=data).status_code, 200)
        self.assertEqual(self.client.get(url, headers=self.owner_headers).status_code, 200)
        self.assertEqual(self.client.get(url, headers=self.other_headers).status_code, 403)
        self.assertEqual(self.client.get(url).status_code, 403)
        self.assertEqual(self.client.delete(url, headers=self.other_headers).status_code, 403)
        self.assertEqual(self.client.delete(url, headers=self.owner_headers).status_code, 200)

    def test_unmatched_paths_are_denied_even_to_authenticated_users(self):
        url = f"{self.base}/users/{self.owner}/private/test"
        data = {"fields": {"value": {"stringValue": "test"}}}
        self.assertEqual(self.client.patch(url, headers=self.owner_headers, json=data).status_code, 403)
        self.assertEqual(self.client.get(url, headers=self.owner_headers).status_code, 403)
        self.assertEqual(self.client.delete(url, headers=self.owner_headers).status_code, 403)

    def test_invalid_saved_routes_are_rejected(self):
        url = f"{self.base}/users/{self.owner}/saved_routes/invalid-route"
        invalid = [
            {"routeId": {"stringValue": "r1"}},
            {"routeId": {"stringValue": "r1"}, "boardStopId": {"integerValue": "1"},
             "alightStopId": {"stringValue": "b"}, "createdAt": {"timestampValue": "2026-01-01T00:00:00Z"}},
            {"routeId": {"stringValue": "r1"}, "boardStopId": {"stringValue": "a"},
             "alightStopId": {"stringValue": "a"}, "createdAt": {"timestampValue": "2026-01-01T00:00:00Z"}},
        ]
        for fields in invalid:
            with self.subTest(fields=fields):
                self.assertEqual(self.client.patch(url, headers=self.owner_headers,
                                                   json={"fields": fields}).status_code, 403)


if __name__ == "__main__":
    unittest.main()
