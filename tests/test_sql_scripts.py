from pathlib import Path
import unittest

import sqlglot


ROOT = Path(__file__).parents[1]
SQL_FILES = sorted(ROOT.glob("**/*.sql"))
OPTIMIZATION = ROOT / "05-optimizacion" / "optimizacion-consultas.sql"


class SqlScriptTests(unittest.TestCase):
    def test_every_sql_file_parses_as_mysql(self):
        self.assertEqual(len(SQL_FILES), 8)
        for sql_file in SQL_FILES:
            with self.subTest(file=sql_file.relative_to(ROOT)):
                source = sql_file.read_text(encoding="utf-8-sig")
                statements = sqlglot.parse(source, read="mysql", error_level="RAISE")
                self.assertTrue(statements)
                self.assertTrue(all(statement is not None for statement in statements))

    def test_all_modules_identify_sample_data_as_synthetic(self):
        for sql_file in SQL_FILES:
            with self.subTest(file=sql_file.relative_to(ROOT)):
                source = sql_file.read_text(encoding="utf-8-sig").lower()
                self.assertIn("synthetic", source)

    def test_optimization_script_uses_isolated_databases_and_has_sample_rows(self):
        source = OPTIMIZATION.read_text(encoding="utf-8-sig").lower()
        self.assertIn("create database mysql_lab_optimization_demo", source)
        self.assertIn("create database mysql_lab_social_demo", source)
        self.assertNotIn("use tienda;", source)
        self.assertIn("insert into orders", source)
        self.assertIn("insert into likes", source)

    def test_date_filters_include_full_end_date_without_wrapping_column(self):
        source = OPTIMIZATION.read_text(encoding="utf-8-sig").lower()
        self.assertNotIn("year(o.order_date)", source)
        self.assertNotIn("between '2023-01-01' and '2023-12-31'", source)
        self.assertNotIn("between '2023-06-01' and '2023-06-30'", source)
        self.assertEqual(source.count("o.order_date < '2024-01-01'"), 4)
        self.assertEqual(source.count("l.created_at < '2023-07-01'"), 4)


if __name__ == "__main__":
    unittest.main()
