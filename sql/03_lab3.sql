-- Lab 3：LLM に渡す前に PII を取り除く
USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE TABLE AI_SEC_HOL.DEMO.SUPPORT_TICKETS (id INT, region STRING, body STRING);
INSERT INTO AI_SEC_HOL.DEMO.SUPPORT_TICKETS VALUES
 (1, 'WEST', '山田太郎です。メールは taro@example.com、電話は 090-1234-5678。請求額が二重です。'),
 (2, 'EAST', 'John Smith, john@example.com, lives in New York. Login fails.'),
 (3, 'WEST', '佐藤花子。住所は大阪市北区…。解約したい。');
GRANT SELECT ON TABLE AI_SEC_HOL.DEMO.SUPPORT_TICKETS TO ROLE AI_ANALYST;

USE ROLE AI_ANALYST;
-- redact モード（デフォルト）：PII をプレースホルダーに置き換える
SELECT id, AI_REDACT(body) AS redacted
FROM AI_SEC_HOL.DEMO.SUPPORT_TICKETS;

-- detect モード：置き換えずに、PII の位置とカテゴリを返す
SELECT id, AI_REDACT(input => body, mode => 'detect') AS detected
FROM AI_SEC_HOL.DEMO.SUPPORT_TICKETS;

-- PII を除いてから要約する
SELECT AI_COMPLETE(
    'llama3.1-8b',
    '以下の問い合わせを1行で要約してください: ' || AI_REDACT(body)
) AS summary
FROM AI_SEC_HOL.DEMO.SUPPORT_TICKETS;
