import test from 'node:test'
import assert from 'node:assert/strict'
import { splitSql, statementAt } from '../src/features/tech/sql-lab/sqlText.ts'

const texts = (s: string) => splitSql(s).map(x => x.text)

test('tách câu theo dấu chấm phẩy, bỏ đoạn chỉ có chú thích', () => {
  assert.deepEqual(texts('-- mở đầu; không phải câu\nSELECT 1;\n\n/* a; /* lồng; */ b */ SELECT 2 ;\n-- hết;'), ['SELECT 1;', 'SELECT 2 ;'])
  assert.deepEqual(texts('SELECT 1'), ['SELECT 1'])
  assert.deepEqual(texts('  ;; \n'), [])
})

test('dấu chấm phẩy trong chuỗi, tên cột và khối $$ không cắt câu', () => {
  assert.deepEqual(texts(`SELECT 'a;''b;' AS "x;y"; SELECT E'a\\';b'; SELECT 'c\\'; SELECT 3`),
    [`SELECT 'a;''b;' AS "x;y";`, `SELECT E'a\\';b';`, `SELECT 'c\\';`, 'SELECT 3'])
  const fn = 'CREATE FUNCTION f() RETURNS int AS $body$ BEGIN RETURN 1; END; $body$ LANGUAGE plpgsql;'
  assert.deepEqual(texts(`${fn} DO $$ BEGIN PERFORM 1; END $$; SELECT $1;`), [fn, 'DO $$ BEGIN PERFORM 1; END $$;', 'SELECT $1;'])
})

test('chuỗi chưa đóng không làm treo', () => {
  assert.equal(splitSql("SELECT 'abc; SELECT 2;").length, 1)
  assert.equal(splitSql('SELECT /* abc; SELECT 2;').length, 1)
})

test('câu tại con trỏ', () => {
  const sql = 'SELECT 1;  -- ghi chú\n-- Bài 2\nSELECT 2;\n'
  const at = (caret: number) => statementAt(sql, caret)?.text
  assert.equal(at(3), 'SELECT 1;')
  assert.equal(at(sql.indexOf('ghi')), 'SELECT 1;')      // cuối dòng của câu vừa viết
  assert.equal(at(sql.indexOf('Bài')), 'SELECT 2;')
  assert.equal(at(sql.length), 'SELECT 2;')
  assert.equal(statementAt('-- trống', 3), undefined)
})
