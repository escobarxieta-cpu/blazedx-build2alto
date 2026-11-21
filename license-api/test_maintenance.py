import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parent))
import main as api


class FakeResult:
    def __init__(self, rows=None):
        self.rows = rows or []

    def fetchall(self):
        return self.rows


class FakeConnection:
    def __init__(self):
        self.settings = {}

    def execute(self, statement, params=None):
        if statement.lstrip().upper().startswith("SELECT"):
            rows = [
                {"setting_key": key, "setting_value": value}
                for key, value in self.settings.items()
            ]
            return FakeResult(rows)
        if statement.lstrip().upper().startswith("INSERT"):
            key, value, _updated_at = params
            if "DO NOTHING" in statement.upper():
                self.settings.setdefault(key, value)
            else:
                self.settings[key] = value
            return FakeResult()
        raise AssertionError(f"Unexpected database statement: {statement}")

    def commit(self):
        pass

    def close(self):
        pass


class MaintenanceTests(unittest.TestCase):
    def test_owner_toggle_is_persisted_and_read_back(self):
        connection = FakeConnection()
        with patch.object(api, "db", return_value=connection):
            api.set_maintenance(True, "Actualización programada")
            status = api.get_maintenance_status()

        self.assertTrue(status["maintenance_enabled"])
        self.assertEqual(status["maintenance_message"], "Actualización programada")

    def test_license_activation_and_validation_are_rejected_during_maintenance(self):
        status = {
            "maintenance_enabled": True,
            "maintenance_message": "Mantenimiento activo",
        }
        with patch.object(api, "get_maintenance_status", return_value=status):
            activation = api.check_license("BLAZED-ABCDE-12345-ZYXWV", "device-id", bind=True)
            validation = api.check_license("BLAZED-ABCDE-12345-ZYXWV", "device-id", bind=False)

        self.assertFalse(activation.valid)
        self.assertFalse(validation.valid)
        self.assertEqual(activation.message, "Mantenimiento activo")
        self.assertEqual(validation.message, "Mantenimiento activo")


if __name__ == "__main__":
    unittest.main()
