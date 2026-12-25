import test from 'node:test'
import assert from 'node:assert/strict'
import { openDatabase } from '../src/features/tech/sql-lab/engine.ts'

test('database trong trình duyệt: dữ liệu mẫu khớp với bài lab và kết quả giữ đúng chữ của PostgreSQL', async () => {
  const db = await openDatabase()
  const one = async (sql: string) => (await db.run(sql)).rows[0]
  try {
    assert.deepEqual(await one('SELECT (SELECT count(*) FROM region), (SELECT count(*) FROM nation), (SELECT count(*) FROM customer), (SELECT count(*) FROM orders)'), ['5', '25', '1500', '15000'])
    // Không có dòng mồ côi, tổng tiền khớp với các dòng hàng, một phần ba khách không có đơn
    assert.deepEqual(await one(`SELECT (SELECT count(*) FROM orders LEFT JOIN customer ON c_custkey = o_custkey WHERE c_custkey IS NULL),
      (SELECT count(*) FROM lineitem LEFT JOIN partsupp ON ps_partkey = l_partkey AND ps_suppkey = l_suppkey WHERE ps_partkey IS NULL),
      (SELECT count(*) FROM orders o WHERE o_totalprice <> (SELECT round(sum(l_extendedprice * (1 + l_tax) * (1 - l_discount)), 2) FROM lineitem WHERE l_orderkey = o_orderkey)),
      (SELECT count(*) FROM orders WHERE o_custkey % 3 = 0)`), ['0', '0', '0', '0'])
    // Hàm phụ và bảng tạm dùng để tạo dữ liệu đã dọn
    assert.deepEqual(await one(`SELECT (SELECT count(*) FROM pg_tables WHERE schemaname = 'public'), (SELECT count(*) FROM pg_proc WHERE pronamespace = 'public'::regnamespace)`), ['8', '0'])

    const types = await db.run(`SELECT 1.50::numeric, DATE '2024-03-05', ARRAY[1,2], NULL, 1 AS x, 2 AS x`)
    assert.deepEqual([types.columns.length, types.rows[0]], [6, ['1.50', '2024-03-05', '{1,2}', null, '1', '2']])
    const many = await db.run('SELECT * FROM lineitem')
    assert.ok(many.total > 50_000 && many.rows.length === 200)

    // Transaction giữ nguyên giữa các lần chạy; lỗi không làm hỏng database
    await db.run('BEGIN'); await db.run('DELETE FROM region'); await db.run('ROLLBACK')
    assert.deepEqual(await one('SELECT count(*) FROM region'), ['5'])
    assert.match((await db.run('SELECT * FROM khong_co')).error!.message, /khong_co/)
    assert.deepEqual((await db.run(`DO $$ BEGIN RAISE NOTICE 'xin chào'; END $$`)).notices, ['xin chào'])
  } finally { await db.close() }
})
