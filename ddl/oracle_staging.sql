-- Oracle staging schema DDL - EDW landing/staging layer
-- Schemas: CBS_STG (core banking), CRD_STG (cards/ATM), PYH_STG (payments hub), FIN_STG (finance)
-- Managed by change control; applied via Flyway job EDW-STG-DDL.

CREATE TABLE CBS_STG.STG_CBS_CUSTOMER (
    CUST_ID                 NUMBER(12) NOT NULL,
    PARTY_TYPE_CD           CHAR(1) NOT NULL,
    FIRST_NAME              VARCHAR2(50),
    LAST_NAME               VARCHAR2(50),
    BIRTH_DT                DATE,
    SEGMENT_CD              VARCHAR2(10),
    RISK_RATING_CD          VARCHAR2(5),
    KYC_STATUS_CD           VARCHAR2(10),
    BRANCH_ID               NUMBER(6) NOT NULL,
    SRC_UPDATED_TS          DATE NOT NULL,
    CONSTRAINT PK_STG_CBS_CUSTOMER PRIMARY KEY (CUST_ID)
);

CREATE TABLE CBS_STG.STG_CBS_CUSTOMER_ADDR (
    ADDR_ID                 NUMBER(12) NOT NULL,
    CUST_ID                 NUMBER(12) NOT NULL,
    ADDR_LINE1              VARCHAR2(100),
    ADDR_LINE2              VARCHAR2(100),
    POST_TOWN               VARCHAR2(50),
    POSTCODE                VARCHAR2(10),
    COUNTRY_CD              CHAR(2) NOT NULL,
    ADDR_TYPE_CD            VARCHAR2(5),
    EFF_FROM_DT             DATE,
    SRC_UPDATED_TS          DATE NOT NULL,
    CONSTRAINT PK_STG_CBS_CUSTOMER_ADDR PRIMARY KEY (ADDR_ID)
);

CREATE TABLE CBS_STG.STG_CBS_ACCOUNT (
    ACCT_ID                 NUMBER(14) NOT NULL,
    CUST_ID                 NUMBER(12) NOT NULL,
    SORT_CODE               CHAR(6) NOT NULL,
    ACCT_NUM                CHAR(8) NOT NULL,
    PRODUCT_CD              VARCHAR2(10),
    CCY_CD                  CHAR(3) NOT NULL,
    OPEN_DT                 DATE,
    CLOSE_DT                DATE,
    STATUS_CD               VARCHAR2(5),
    INTEREST_RATE           NUMBER(7,4) NOT NULL,
    SRC_UPDATED_TS          DATE NOT NULL,
    CONSTRAINT PK_STG_CBS_ACCOUNT PRIMARY KEY (ACCT_ID)
);

CREATE TABLE CBS_STG.STG_CBS_PRODUCT (
    PRODUCT_CD              VARCHAR2(10) NOT NULL,
    PRODUCT_NAME            VARCHAR2(60),
    PRODUCT_FAMILY_CD       VARCHAR2(10),
    STATUS_CD               VARCHAR2(5),
    SRC_UPDATED_TS          DATE NOT NULL,
    CONSTRAINT PK_STG_CBS_PRODUCT PRIMARY KEY (PRODUCT_CD)
);

CREATE TABLE CBS_STG.STG_CBS_BRANCH (
    BRANCH_ID               NUMBER(6) NOT NULL,
    BRANCH_NAME             VARCHAR2(60),
    REGION_CD               VARCHAR2(10),
    STATUS_CD               VARCHAR2(5),
    SRC_UPDATED_TS          DATE NOT NULL,
    CONSTRAINT PK_STG_CBS_BRANCH PRIMARY KEY (BRANCH_ID)
);

CREATE TABLE CBS_STG.STG_CBS_TXN_POSTING (
    POSTING_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    POSTING_DT              DATE NOT NULL,
    VALUE_DT                DATE,
    TXN_TYPE_CD             VARCHAR2(5),
    TXN_AMT                 NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    DR_CR_IND               CHAR(1) NOT NULL,
    CHANNEL_CD              VARCHAR2(5),
    NARRATIVE               VARCHAR2(140),
    BATCH_ID                NUMBER(10) NOT NULL,
    CONSTRAINT PK_STG_CBS_TXN_POSTING PRIMARY KEY (POSTING_ID)
);

CREATE TABLE CBS_STG.STG_CBS_STANDING_ORDER (
    SO_ID                   NUMBER(12) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    FREQ_CD                 VARCHAR2(5),
    SO_AMT                  NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    NEXT_RUN_DT             DATE,
    STATUS_CD               VARCHAR2(5),
    SRC_UPDATED_TS          DATE NOT NULL,
    CONSTRAINT PK_STG_CBS_STANDING_ORDER PRIMARY KEY (SO_ID)
);

CREATE TABLE CRD_STG.STG_CARD_TXN (
    CARD_TXN_ID             NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    CARD_NUM_MASKED         VARCHAR2(19),
    TXN_DT                  DATE NOT NULL,
    TXN_AMT                 NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    MCC_CD                  CHAR(4) NOT NULL,
    MERCHANT_NAME           VARCHAR2(60),
    AUTH_CODE               VARCHAR2(6),
    DR_CR_IND               CHAR(1) NOT NULL,
    CONSTRAINT PK_STG_CARD_TXN PRIMARY KEY (CARD_TXN_ID)
);

CREATE TABLE CRD_STG.STG_ATM_TXN (
    ATM_TXN_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    ATM_ID                  VARCHAR2(10),
    TXN_DT                  DATE NOT NULL,
    TXN_AMT                 NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    TXN_TYPE_CD             VARCHAR2(5),
    RESPONSE_CD             CHAR(2) NOT NULL,
    CONSTRAINT PK_STG_ATM_TXN PRIMARY KEY (ATM_TXN_ID)
);

CREATE TABLE CBS_STG.STG_CHQ_TXN (
    CHQ_TXN_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    CHQ_NUM                 VARCHAR2(10),
    TXN_DT                  DATE NOT NULL,
    TXN_AMT                 NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    CLEARING_STATUS_CD      VARCHAR2(5),
    DR_CR_IND               CHAR(1) NOT NULL,
    CONSTRAINT PK_STG_CHQ_TXN PRIMARY KEY (CHQ_TXN_ID)
);

CREATE TABLE FIN_STG.STG_GL_POSTING (
    GL_POSTING_ID           NUMBER(16) NOT NULL,
    GL_ACCOUNT_CD           VARCHAR2(10) NOT NULL,
    COST_CENTRE_CD          VARCHAR2(6),
    POSTING_DT              DATE NOT NULL,
    POSTING_AMT             NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    DR_CR_IND               CHAR(1) NOT NULL,
    SOURCE_SYSTEM_CD        VARCHAR2(5),
    CONSTRAINT PK_STG_GL_POSTING PRIMARY KEY (GL_POSTING_ID)
);

CREATE TABLE FIN_STG.STG_GL_ACCOUNT (
    GL_ACCOUNT_CD           VARCHAR2(10) NOT NULL,
    GL_ACCOUNT_NAME         VARCHAR2(80),
    GL_CLASS_CD             VARCHAR2(10),
    IFRS9_STAGE_CD          VARCHAR2(5),
    STATUS_CD               VARCHAR2(5),
    CONSTRAINT PK_STG_GL_ACCOUNT PRIMARY KEY (GL_ACCOUNT_CD)
);

CREATE TABLE FIN_STG.STG_FX_RATE (
    FROM_CCY_CD             CHAR(3) NOT NULL,
    TO_CCY_CD               CHAR(3) NOT NULL,
    RATE_DT                 DATE NOT NULL,
    MID_RATE                NUMBER(15,8) NOT NULL,
    CONSTRAINT PK_STG_FX_RATE PRIMARY KEY (FROM_CCY_CD, TO_CCY_CD, RATE_DT)
);

CREATE TABLE PYH_STG.STG_PAY_BACS (
    PAYMENT_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    CP_SORT_CODE            CHAR(6) NOT NULL,
    CP_ACCT_NUM             CHAR(8) NOT NULL,
    PAYMENT_DT              DATE NOT NULL,
    PAYMENT_AMT             NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    SCHEME_REF              VARCHAR2(35),
    STATUS_CD               VARCHAR2(5),
    DR_CR_IND               CHAR(1) NOT NULL,
    CONSTRAINT PK_STG_PAY_BACS PRIMARY KEY (PAYMENT_ID)
);

CREATE TABLE PYH_STG.STG_PAY_CHAPS (
    PAYMENT_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    CP_BIC                  VARCHAR2(11),
    CP_IBAN                 VARCHAR2(34),
    PAYMENT_DT              DATE NOT NULL,
    PAYMENT_AMT             NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    SCHEME_REF              VARCHAR2(35),
    STATUS_CD               VARCHAR2(5),
    DR_CR_IND               CHAR(1) NOT NULL,
    CONSTRAINT PK_STG_PAY_CHAPS PRIMARY KEY (PAYMENT_ID)
);

CREATE TABLE PYH_STG.STG_PAY_FPS (
    PAYMENT_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    CP_SORT_CODE            CHAR(6) NOT NULL,
    CP_ACCT_NUM             CHAR(8) NOT NULL,
    PAYMENT_DT              DATE NOT NULL,
    PAYMENT_AMT             NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    SCHEME_REF              VARCHAR2(35),
    STATUS_CD               VARCHAR2(5),
    DR_CR_IND               CHAR(1) NOT NULL,
    CONSTRAINT PK_STG_PAY_FPS PRIMARY KEY (PAYMENT_ID)
);

CREATE TABLE PYH_STG.STG_PAY_SEPA (
    PAYMENT_ID              NUMBER(16) NOT NULL,
    ACCT_ID                 NUMBER(14) NOT NULL,
    CP_BIC                  VARCHAR2(11),
    CP_IBAN                 VARCHAR2(34),
    PAYMENT_DT              DATE NOT NULL,
    PAYMENT_AMT             NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    SCHEME_REF              VARCHAR2(35),
    STATUS_CD               VARCHAR2(5),
    DR_CR_IND               CHAR(1) NOT NULL,
    CONSTRAINT PK_STG_PAY_SEPA PRIMARY KEY (PAYMENT_ID)
);

CREATE TABLE PYH_STG.STG_PAY_REJECT (
    REJECT_ID               NUMBER(16) NOT NULL,
    PAYMENT_ID              NUMBER(16) NOT NULL,
    SCHEME_CD               VARCHAR2(5),
    REJECT_REASON_CD        VARCHAR2(10),
    REJECT_DT               DATE NOT NULL,
    PAYMENT_AMT             NUMBER(18,2) NOT NULL,
    CCY_CD                  CHAR(3) NOT NULL,
    STATUS_CD               VARCHAR2(5),
    CONSTRAINT PK_STG_PAY_REJECT PRIMARY KEY (REJECT_ID)
);

