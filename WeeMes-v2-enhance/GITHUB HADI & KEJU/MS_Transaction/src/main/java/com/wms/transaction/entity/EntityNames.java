package com.wms.transaction.entity;

public final class EntityNames {

    private EntityNames() {}

    public static final class MstProducts {
        private MstProducts() {}

        public static final String TABLE_NAME = "mst_products";
        public static final String PRODUCT_ID = "product_id";
        public static final String PRODUCT_NAME = "product_name";   
        public static final String NAV_PRICE = "nav_price";
        public static final String CUT_OFF_TIME = "cutoff_time";
        public static final String PRODUCT_TYPE_ID = "product_type_id";
        public static final String PRODUCT_TYPE = "product_type";
        public static final String UPDATED_AT = "updated_at";
    }

    public static final class NavBalance {
        private NavBalance() {}

        public static final String TABLE_NAME = "nav_balance";
        public static final String NAV_ID = "nav_id";
        public static final String ID_PRODUCT = "id_product";
        public static final String NAV_PRICE = "nav_price";
        public static final String NAV_DATE = "nav_date";
        public static final String CREATED_AT = "created_at";
    }

    public static final class Transaction {
        private Transaction() {}

        public static final String TABLE_NAME = "transaction";
        public static final String TRANSACTION_ID = "transaction_id";
        public static final String ID_CUSTOMER = "id_customer";
        public static final String ID_PRODUCT = "id_product";
        public static final String ID_GOAL = "id_goal";
        public static final String TYPE = "type";
        public static final String AMOUNT = "amount";
        public static final String STATUS = "status";
        public static final String NAV_DATE = "nav_date";
        public static final String SETTLED_UNITS = "settled_units";
        public static final String CREATED_AT = "created_at";
    }
    public static final class Portfolios {
        private Portfolios() {}

        public static final String TABLE_NAME = "portfolios";
        public static final String PORTFOLIO_ID = "portfolio_id";
        public static final String ID_CUSTOMER = "id_customer";
        public static final String ID_GOAL = "id_goal";
        public static final String ID_PRODUCT = "id_product";
        public static final String CURRENT_UNIT = "current_unit";
    
    }
}