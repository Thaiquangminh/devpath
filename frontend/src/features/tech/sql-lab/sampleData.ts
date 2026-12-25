/**
 * Bộ TPC-H thu nhỏ (khoảng 1% của sf=1) để các lab SQL chạy được ngay trong trình duyệt.
 * Mọi giá trị tính từ khóa bằng hàm băm nên lần nào tạo cũng giống nhau. Giữ các quy luật mà bài tập dựa vào:
 * khách có mã chia hết cho 3 không có đơn, mã đơn cách quãng, trạng thái đơn suy ra từ các dòng hàng.
 */
export const sampleData = `

CREATE FUNCTION public.r(k bigint, seed bigint, n bigint) RETURNS bigint LANGUAGE sql IMMUTABLE
  AS $$ SELECT (hashint8extended(k, seed) & 9223372036854775807) % n $$;

CREATE FUNCTION public.pick(k bigint, seed bigint, list text[]) RETURNS text LANGUAGE sql IMMUTABLE
  AS $$ SELECT list[1 + (hashint8extended(k, seed) & 9223372036854775807) % cardinality(list)] $$;

CREATE FUNCTION public.words(k bigint, seed bigint) RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT public.pick(k, seed, '{quickly,carefully,slyly,furiously,blithely,fluffily}') || ' ' || public.pick(k, seed + 1, '{final,regular,express,pending,special,ironic,bold}') || ' '
    || public.pick(k, seed + 2, '{deposits,requests,accounts,packages,instructions,theodolites}') || ' ' || public.pick(k, seed + 3, '{sleep,haggle,nag,wake,cajole,detect}') $$;

CREATE TABLE region (r_regionkey int CONSTRAINT pk_region PRIMARY KEY, r_name varchar(25) NOT NULL, r_comment varchar(152));

CREATE TABLE nation (n_nationkey int CONSTRAINT pk_nation PRIMARY KEY, n_name varchar(25) NOT NULL, n_regionkey int NOT NULL, n_comment varchar(152));

CREATE TABLE supplier (s_suppkey int CONSTRAINT pk_supplier PRIMARY KEY, s_name varchar(25) NOT NULL, s_address varchar(40) NOT NULL, s_nationkey int NOT NULL, s_phone varchar(15) NOT NULL, s_acctbal numeric(15,2) NOT NULL, s_comment varchar(101) NOT NULL);

CREATE TABLE customer (c_custkey int CONSTRAINT pk_customer PRIMARY KEY, c_name varchar(25) NOT NULL, c_address varchar(40) NOT NULL, c_nationkey int NOT NULL, c_phone varchar(15) NOT NULL, c_acctbal numeric(15,2) NOT NULL, c_mktsegment varchar(10) NOT NULL, c_comment varchar(117) NOT NULL);

CREATE TABLE part (p_partkey int CONSTRAINT pk_part PRIMARY KEY, p_name varchar(55) NOT NULL, p_mfgr varchar(25) NOT NULL, p_brand varchar(10) NOT NULL, p_type varchar(25) NOT NULL, p_size int NOT NULL, p_container varchar(10) NOT NULL, p_retailprice numeric(15,2) NOT NULL, p_comment varchar(23) NOT NULL);

CREATE TABLE partsupp (ps_partkey int NOT NULL, ps_suppkey int NOT NULL, ps_availqty int NOT NULL, ps_supplycost numeric(15,2) NOT NULL, ps_comment varchar(199) NOT NULL, CONSTRAINT pk_partsupp PRIMARY KEY (ps_partkey, ps_suppkey));

CREATE TABLE orders (o_orderkey bigint CONSTRAINT pk_orders PRIMARY KEY, o_custkey int NOT NULL, o_orderstatus varchar(1) NOT NULL, o_totalprice numeric(15,2) NOT NULL, o_orderdate date NOT NULL, o_orderpriority varchar(15) NOT NULL, o_clerk varchar(15) NOT NULL, o_shippriority int NOT NULL, o_comment varchar(79) NOT NULL);

CREATE TABLE lineitem (l_orderkey bigint NOT NULL, l_partkey int NOT NULL, l_suppkey int NOT NULL, l_linenumber int NOT NULL, l_quantity numeric(15,2) NOT NULL, l_extendedprice numeric(15,2) NOT NULL, l_discount numeric(15,2) NOT NULL, l_tax numeric(15,2) NOT NULL, l_returnflag varchar(1) NOT NULL, l_linestatus varchar(1) NOT NULL, l_shipdate date NOT NULL, l_commitdate date NOT NULL, l_receiptdate date NOT NULL, l_shipinstruct varchar(25) NOT NULL, l_shipmode varchar(10) NOT NULL, l_comment varchar(44) NOT NULL, CONSTRAINT pk_lineitem PRIMARY KEY (l_orderkey, l_linenumber));

INSERT INTO region SELECT i - 1, name, words(i, 1) FROM unnest('{AFRICA,AMERICA,ASIA,EUROPE,MIDDLE EAST}'::text[]) WITH ORDINALITY t(name, i);

INSERT INTO nation SELECT i - 1, split_part(x, ':', 1), split_part(x, ':', 2)::int, words(i, 5)
  FROM unnest('{ALGERIA:0,ARGENTINA:1,BRAZIL:1,CANADA:1,EGYPT:4,ETHIOPIA:0,FRANCE:3,GERMANY:3,INDIA:2,INDONESIA:2,IRAN:4,IRAQ:4,JAPAN:2,JORDAN:4,KENYA:0,MOROCCO:0,MOZAMBIQUE:0,PERU:1,CHINA:2,ROMANIA:3,SAUDI ARABIA:4,VIETNAM:2,RUSSIA:3,UNITED KINGDOM:3,UNITED STATES:1}'::text[]) WITH ORDINALITY t(x, i);

INSERT INTO supplier SELECT k, 'Supplier#' || lpad(k::text, 9, '0'), substr(md5(k::text), 1, 18), nk, format('%s-%s-%s-%s', nk + 10, 100 + r(k, 11, 900), 100 + r(k, 12, 900), 1000 + r(k, 13, 9000)), (r(k, 14, 1099999) - 99999) / 100.0, words(k, 15)
  FROM (SELECT k, r(k, 10, 25) nk FROM generate_series(1, 100) k) t;

INSERT INTO customer SELECT k, 'Customer#' || lpad(k::text, 9, '0'), substr(md5('c' || k), 1, 20), nk, format('%s-%s-%s-%s', nk + 10, 100 + r(k, 21, 900), 100 + r(k, 22, 900), 1000 + r(k, 23, 9000)), (r(k, 24, 1099999) - 99999) / 100.0, pick(k, 25, '{AUTOMOBILE,BUILDING,FURNITURE,MACHINERY,HOUSEHOLD}'), words(k, 26)
  FROM (SELECT k, r(k, 20, 25) nk FROM generate_series(1, 1500) k) t;

INSERT INTO part SELECT k, pick(k, 30, '{almond,azure,blue,chocolate,forest,green,ivory,lemon,navy,red,steel,white}') || ' ' || pick(k, 31, '{antique,burlywood,cyan,dark,frosted,green,hot,light,pale,royal,steel,tan}') || ' ' || pick(k, 32, '{aquamarine,beige,coral,gold,lace,mint,olive,peach,rose,sky,tomato,violet}'),
    'Manufacturer#' || m, 'Brand#' || m || 1 + r(k, 34, 5), pick(k, 35, '{STANDARD,SMALL,MEDIUM,LARGE,ECONOMY,PROMO}') || ' ' || pick(k, 36, '{ANODIZED,BURNISHED,PLATED,POLISHED,BRUSHED}') || ' ' || pick(k, 37, '{TIN,NICKEL,BRASS,STEEL,COPPER}'), 1 + r(k, 38, 50),
    pick(k, 39, '{SM,LG,MED,JUMBO,WRAP}') || ' ' || pick(k, 40, '{CASE,BOX,BAG,JAR,PKG,PACK,CAN,DRUM}'), (90000 + (k / 10) % 20001 + 100 * (k % 1000)) / 100.0, substr(words(k, 41), 1, 23)
  FROM (SELECT k, 1 + r(k, 33, 5) m FROM generate_series(1, 2000) k) t;

INSERT INTO partsupp SELECT k, (k + i * 25 + k / 100) % 100 + 1, 1 + r(k * 4 + i, 50, 9999), (100 + r(k * 4 + i, 51, 99901)) / 100.0, words(k * 4 + i, 52) FROM generate_series(1, 2000) k, generate_series(0, 3) i;

CREATE TABLE raw_orders AS SELECT ((n - 1) / 8) * 32 + (n - 1) % 8 + 1 AS k, 3 * (c / 2) + 1 + c % 2 AS cust, date '1992-01-01' + r(n, 61, 2406)::int AS d, 1 + r(n, 62, 7) AS lines
  FROM (SELECT n::bigint, r(n, 60, 1000) c FROM generate_series(1, 15000) n) t;

INSERT INTO lineitem SELECT k, pk, (pk + r(id, 71, 4) * 25 + pk / 100) % 100 + 1, line, q, q * (90000 + (pk / 10) % 20001 + 100 * (pk % 1000)) / 100.0, r(id, 73, 11) / 100.0, r(id, 74, 9) / 100.0,
    CASE WHEN ship + got > date '1995-06-17' THEN 'N' ELSE pick(id, 75, '{R,A}') END, CASE WHEN ship > date '1995-06-17' THEN 'O' ELSE 'F' END, ship, d + 30 + r(id, 76, 61)::int, ship + got,
    pick(id, 77, '{DELIVER IN PERSON,COLLECT COD,NONE,TAKE BACK RETURN}'), pick(id, 78, '{REG AIR,AIR,RAIL,SHIP,TRUCK,MAIL,FOB}'), words(id, 79)
  FROM (SELECT k, line, id, d, 1 + r(id, 70, 2000) pk, 1 + r(id, 72, 50) q, d + 1 + r(id, 80, 121)::int ship, 1 + r(id, 81, 30)::int got FROM (SELECT o.*, line, k * 8 + line AS id FROM raw_orders o, generate_series(1, o.lines) line) a) b;

INSERT INTO orders SELECT k, cust, s, total, d, pick(k, 90, '{1-URGENT,2-HIGH,3-MEDIUM,4-NOT SPECIFIED,5-LOW}'), 'Clerk#' || lpad((1 + r(k, 91, 1000))::text, 9, '0'), 0, words(k, 92)
  FROM raw_orders JOIN (SELECT l_orderkey, CASE WHEN min(l_linestatus) = max(l_linestatus) THEN min(l_linestatus) ELSE 'P' END s, round(sum(l_extendedprice * (1 + l_tax) * (1 - l_discount)), 2) total FROM lineitem GROUP BY 1) l ON l_orderkey = k;

DROP TABLE raw_orders;

DROP FUNCTION public.words(bigint, bigint), public.pick(bigint, bigint, text[]), public.r(bigint, bigint, bigint);

ANALYZE;
`
