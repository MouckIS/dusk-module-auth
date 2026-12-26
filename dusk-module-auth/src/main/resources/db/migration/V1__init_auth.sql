-- DuskMS auth 模块基线迁移脚本
-- 合并原 V1__init_20200630 ~ V18__logAddResult_202111230001 与全部 R__ 可重复脚本。
-- 相较原脚本链去掉了“建后即删”的临时表/临时列与无效增删列，最终表结构与原脚本链一致。

-- =============================================================================
-- 1. 基础表
-- =============================================================================

create table if not exists sys_edition
(
    id                        int8           not null,
    create_id                 int8,
    create_time               timestamp,
    annual_price              numeric(19, 2),
    display_name              varchar(64),
    dr                        int4,
    expiring_edition_id       int8,
    last_modify_id            int8,
    last_modify_time          timestamp,
    monthly_price             numeric(19, 2),
    name                      varchar(32),
    trial_day_count           int4,
    version                   int4,
    waiting_day_after_expire  int4,
    primary key (id)
);

create table if not exists sys_user
(
    id                                     int8         not null,
    create_id                              int8,
    create_time                            timestamp,
    dr                                     int4,
    last_modify_id                         int8,
    last_modify_time                       timestamp,
    tenant_id                              int8,
    version                                int4,
    access_failed_count                    int4         default 0,
    active                                 boolean      not null,
    admin                                  boolean      not null,
    default_station                        int8,
    email_address                          varchar(255),
    email_confirmed                        boolean      not null,
    lockout_end_date_utc                   timestamp,
    name                                   varchar(255),
    password                               varchar(255),
    phone_confirmed                        boolean      not null,
    phone_no                               varchar(255),
    profile_picture_id                     int8,
    should_change_password_on_next_login   boolean      default false,
    sur_name                               varchar(255),
    user_name                              varchar(255),
    work_number                            varchar(50),
    signature_picture_id                   int8,
    active_start_date                      timestamp,
    active_end_date                        timestamp,
    id_card                                varchar(255),
    access_card                            varchar(255),
    user_type                              varchar(255),
    job                                    varchar(255),
    enter_date                             date,
    user_status                            varchar(20),
    primary key (id)
);

create table if not exists sys_organization
(
    id               int8         not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    code             varchar(255),
    display_name     varchar(255),
    sort_index       int4,
    station          boolean,
    parent_id        int8,
    serial_no        varchar(255),
    path             varchar(255),
    station_enabled  boolean      default true,
    type             varchar(255),
    label            varchar(255),
    description      varchar(1000),
    primary key (id)
);

create table if not exists sys_org_user
(
    user_id int8 not null,
    org_id  int8 not null
);

create table if not exists sys_role
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    is_default       boolean not null,
    role_code        varchar(255),
    role_name        varchar(255),
    primary key (id)
);

create table if not exists sys_user_role
(
    user_id int8 not null,
    role_id int8 not null
);

create table if not exists sys_permissions
(
    id           int8    not null,
    create_id    int8,
    create_time  timestamp,
    name         varchar(255),
    tenant_id    int8,
    role_id      int8    not null,
    business_key varchar(255),
    primary key (id)
);

create table if not exists sys_tenant
(
    id                          int8         not null,
    create_id                   int8,
    create_time                 timestamp,
    active                      boolean      not null,
    conn_password               varchar(255),
    conn_url                    varchar(255),
    conn_user_name              varchar(255),
    deleter_user_id             varchar(255),
    deletion_time               timestamp,
    dr                          int4,
    in_trial_period             boolean,
    last_modify_id              int8,
    last_modify_time            timestamp,
    logo_file_type              varchar(255),
    logo_id                     varchar(255),
    name                        varchar(255),
    subscription_end_date_utc   timestamp,
    tenant_name                 varchar(255),
    use_default_db              boolean      not null,
    version                     int4,
    edition_id                  int8,
    description                 varchar(255),
    app_download_url            varchar(255),
    primary key (id)
);

create table if not exists sys_setting
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    name             varchar(255),
    tenant_id        int8,
    user_id          int8,
    value            varchar(1000),
    version          int4,
    station_id       int8,
    primary key (id)
);

create table if not exists sys_feature_value
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    description      varchar(255),
    edition_id       int8,
    last_modify_id   int8,
    last_modify_time timestamp,
    name             varchar(255),
    tenant_id        int8,
    value            varchar(255),
    version          int4,
    primary key (id)
);

create table if not exists sys_audit_logs
(
    id                   int8            not null,
    browser_info         varchar(1024),
    client_ip_address    varchar(255),
    create_id            int8,
    execution_duration   int4            not null,
    execution_time       timestamp,
    method_name          varchar(255),
    service_name         varchar(255),
    tenant_id            int8,
    exception            varchar(10485760),
    parameters           varchar(10485760),
    result               varchar(10485760),
    org_id               varchar(5000),
    primary key (id)
);

-- =============================================================================
-- 2. 待办 / 扩展字段
-- =============================================================================

create table if not exists sys_todos
(
    id                int8    not null,
    create_id         int8,
    create_time       timestamp,
    dr                int4,
    last_modify_id    int8,
    last_modify_time  timestamp,
    tenant_id         int8,
    version           int4,
    business_id       varchar(50),
    extensions        varchar(2000),
    finish            boolean not null,
    finish_time       timestamp,
    finish_use_id     int8,
    state             varchar(255),
    target_type       varchar(255),
    title             varchar(255),
    type              varchar(50),
    type_name         varchar(50),
    org_id            int8,
    starter           varchar(255),
    pre_handler       varchar(255),
    sub_type          varchar(50),
    sub_business_id   varchar(50),
    primary key (id)
);

create table if not exists sys_todo_permissions
(
    id          int8    not null,
    create_id   int8,
    create_time timestamp,
    permission  varchar(255),
    todo_id     int8,
    primary key (id)
);

create table if not exists sys_todo_ignore
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    version          int4,
    dr               int4,
    tenant_id        int8,
    todo_id          int8,
    primary key (id)
);

create table if not exists sys_todo_read
(
    id          int8    not null,
    create_id   int8,
    create_time timestamp,
    user_id     int8,
    todo_id     int8,
    primary key (id)
);

create table if not exists sys_tenant_permissions
(
    id          int8    not null,
    create_id   int8,
    create_time timestamp,
    edition_id  int8,
    name        varchar(255),
    primary key (id)
);

create table if not exists sys_extend_field
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    version          int4,
    dr               int4,
    tenant_id        int8,
    entity_id        int8,
    entity_class     varchar(255),
    key              varchar(50),
    value            varchar(2000),
    primary key (id)
);

-- =============================================================================
-- 3. 用户附属 / 登录 / 组织管理
-- =============================================================================

create table if not exists user_wx_relation
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    app_id           varchar(255),
    open_id          varchar(255),
    user_id          int8,
    primary key (id)
);

create table if not exists user_fingerprint
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    data             varchar(1048576),
    from_enum        varchar(255),
    name             varchar(255),
    size             int4,
    user_id          int8,
    user_seq         int4,
    primary key (id)
);

create table if not exists sys_user_login_log
(
    id             int8    not null,
    tenant_id      int8,
    user_name      varchar(255),
    log_type       varchar(30),
    operation_time timestamp,
    ip             varchar(255),
    browser_info   varchar(1024),
    success        bool,
    msg            varchar(1024),
    primary key (id)
);

create table if not exists sys_org_manager
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    version          int4,
    dr               int4,
    tenant_id        int8,
    user_id          int8,
    org_id           int8,
    primary key (id)
);

create table if not exists sys_station
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    version          int4,
    dr               int4,
    tenant_id        int8,
    serial_no        varchar(100),
    parent_id        int8,
    path             varchar(255),
    display_name     varchar(255),
    sort_index       int4,
    primary key (id)
);

create table if not exists sys_station_user
(
    user_id    int8 not null,
    station_id int8 not null
);

-- =============================================================================
-- 4. 仪表盘 / 动态菜单 / 数据展示
-- =============================================================================

create table if not exists common_favorite
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    name             varchar(255) not null,
    type             varchar(100) not null,
    content          varchar(10485760),
    org_id           int8,
    is_public        bool,
    primary key (id)
);

create table if not exists dashboard_theme
(
    id                int8    not null,
    create_id         int8,
    create_time       timestamp,
    dr                int4,
    last_modify_id    int8,
    last_modify_time  timestamp,
    tenant_id         int8,
    version           int4,
    name              varchar(255),
    theme_type        varchar(255),
    title             varchar(255),
    show_time         bool,
    show_weather      bool,
    description       varchar(255),
    main_page         bool,
    primary key (id)
);

create table if not exists dashboard_premission
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    theme_id         int8,
    role_id          int8,
    primary key (id)
);

create table if not exists dashboard_module
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    name             varchar(255),
    code             varchar(255),
    center_module    bool,
    primary key (id)
);

create table if not exists dashboard_classify
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    name             varchar(255),
    layout_id        varchar(255),
    theme_id         int8,
    seq              int4,
    zone_num         int4,
    constraint module_classify_pkey primary key (id)
);

create table if not exists dashboard_module_item
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    code             varchar(255),
    name             varchar(255),
    detail_path      varchar(255),
    module_type      varchar(255),
    data_source      varchar(4000),
    chart_type       varchar(255),
    module_id        int8,
    primary key (id)
);

create table if not exists dashboard_zone
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    dr               int4,
    last_modify_id   int8,
    last_modify_time timestamp,
    tenant_id        int8,
    version          int4,
    name             varchar(255),
    classify_id      int8,
    orientation      varchar(255),
    zone_position    int4,
    primary key (id)
);

create table if not exists dashboard_zone_item_ref
(
    id              int8    not null,
    module_id       int8,
    module_item_id  int8,
    zone_id         int8,
    seq             int4,
    chart_color     varchar(255),
    graph_id        int8,
    primary key (id)
);

create table if not exists sys_data_display_set
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    version          int4,
    dr               int4,
    tenant_id        int8,
    display_type     varchar(255),
    primary key (id)
);

create table if not exists sys_page_quick_entry
(
    id               int8    not null,
    create_id        int8,
    create_time      timestamp,
    last_modify_id   int8,
    last_modify_time timestamp,
    version          int4,
    dr               int4,
    tenant_id        int8,
    route_name       varchar(255),
    primary key (id)
);

-- =============================================================================
-- 5. 权限注册中心与权限事件推送
-- =============================================================================

create table if not exists sys_registry_service
(
    id                       int8         not null,
    create_id                int8,
    create_time              timestamp,
    service_id               varchar(128) not null,
    display_name             varchar(255),
    default_release_version  varchar(64),
    resource_revision        int8         not null default 0,
    primary key (id)
);

create table if not exists sys_registry_release
(
    id                        int8         not null,
    create_id                 int8,
    create_time               timestamp,
    service_id                int8         not null,
    service_version           varchar(64)  not null,
    status                    varchar(32)  not null,
    resource_version          varchar(128),
    zero_instance_since       timestamp,
    last_synced_at            timestamp,
    activated_at              timestamp,
    retired_at                timestamp,
    activation_blocked_reason varchar(1000),
    primary key (id),
    constraint uk_registry_release_identity
        unique (service_id, service_version, resource_version),
    constraint fk_registry_release_service
        foreign key (service_id) references sys_registry_service (id)
);

create table if not exists sys_registry_resource
(
    id                       int8         not null,
    create_id                int8,
    create_time              timestamp,
    release_id               int8         not null,
    resource_id              varchar(128),
    http_method              varchar(16)  not null,
    path                     varchar(512) not null,
    permission_code          varchar(255),
    pending_permission_code  varchar(255),
    status                   varchar(32)  not null,
    status_changed_at        timestamp,
    primary key (id),
    constraint uk_registry_resource_release_method_path
        unique (release_id, http_method, path),
    constraint fk_registry_resource_release
        foreign key (release_id) references sys_registry_release (id)
);

create table if not exists sys_registry_permission
(
    id                   int8         not null,
    create_id            int8,
    create_time          timestamp,
    code                 varchar(255) not null,
    display_name         varchar(255),
    status               varchar(32)  not null,
    multi_tenancy_sides  varchar(16),
    source_service_id    varchar(128),
    orphaned_at          timestamp,
    disabled_at          timestamp,
    primary key (id)
);

create table if not exists sys_registry_rebind_request
(
    id                        int8         not null,
    create_id                 int8,
    create_time               timestamp,
    service_id                varchar(128) not null,
    candidate_release_id      int8         not null,
    http_method               varchar(16)  not null,
    path                      varchar(512) not null,
    old_permission_code       varchar(255) not null,
    new_permission_code       varchar(255) not null,
    status                    varchar(16)  not null,
    requested_at              timestamp,
    decided_at                timestamp,
    decided_by                varchar(128),
    decision_reason           varchar(1000),
    activation_blocked_reason varchar(1000),
    primary key (id)
);

create table if not exists sys_authz_outbox_event
(
    id                 int8         not null,
    create_id          int8,
    create_time        timestamp,
    event_type         varchar(64)  not null,
    biz_key            varchar(255),
    ref_key            varchar(255),
    payload            text         not null,
    status             varchar(16)  not null,
    attempts           int4         not null default 0,
    next_retry_at      timestamp,
    last_error         varchar(1000),
    sent_at            timestamp,
    revision           int8         not null default 0,
    projection_status  varchar(16)  not null default 'PENDING',
    projected_at       timestamp,
    lease_owner        varchar(128),
    lease_until        timestamp,
    primary key (id)
);

create table if not exists sys_authz_role_version
(
    id                  int8    not null,
    create_id           int8,
    create_time         timestamp,
    role_id             int8    not null,
    tenant_id           int8,
    permission_version  int8    not null,
    tenant_scope        varchar(64) not null,
    primary key (id)
);

create table if not exists sys_authz_subject_version
(
    id               int8        not null,
    create_id        int8,
    create_time      timestamp,
    tenant_scope     varchar(64) not null,
    user_id          int8        not null,
    subject_version  int8        not null,
    primary key (id)
);

-- =============================================================================
-- 6. 数据维度（原 common-core 业务表，归属 auth-dimension）
-- =============================================================================

create table if not exists sys_data_dimension
(
    id               bigint       not null primary key,
    dimension_name   varchar(100) not null,
    dimension_code   varchar(100) not null,
    dimension_desc   varchar(500),
    enabled          boolean      not null default true,
    create_id        bigint,
    create_time      timestamp,
    last_modify_id   bigint,
    last_modify_time timestamp,
    version          int          not null default 0,
    dr               int          not null default 0,
    tenant_id        bigint
);

create unique index if not exists uk_dimension_code_tenant on sys_data_dimension (dimension_code, tenant_id);

comment on table sys_data_dimension is '数据维度表';
comment on column sys_data_dimension.dimension_name is '维度名称';
comment on column sys_data_dimension.dimension_code is '维度编码';
comment on column sys_data_dimension.dimension_desc is '维度描述';
comment on column sys_data_dimension.enabled is '是否启用';

create table if not exists sys_dimension_value
(
    id               bigint       not null primary key,
    dimension_id     bigint       not null,
    value_code       varchar(100) not null,
    value_name       varchar(200) not null,
    value_desc       varchar(500),
    sort_index       int,
    enabled          boolean      not null default true,
    create_id        bigint,
    create_time      timestamp,
    last_modify_id   bigint,
    last_modify_time timestamp,
    version          int          not null default 0,
    dr               int          not null default 0,
    tenant_id        bigint
);

create unique index if not exists uk_dim_value_code_tenant on sys_dimension_value (dimension_id, value_code, tenant_id);
create index if not exists idx_dim_value_dimension_id on sys_dimension_value (dimension_id);

comment on table sys_dimension_value is '维度值表';
comment on column sys_dimension_value.dimension_id is '所属维度ID';
comment on column sys_dimension_value.value_code is '维度值编码';
comment on column sys_dimension_value.value_name is '维度值名称';
comment on column sys_dimension_value.value_desc is '维度值描述';
comment on column sys_dimension_value.sort_index is '排序号';
comment on column sys_dimension_value.enabled is '是否启用';

create table if not exists sys_user_dimension_permission
(
    id                 bigint not null primary key,
    user_id            bigint not null,
    dimension_id       bigint not null,
    dimension_value_id bigint not null,
    create_id          bigint,
    create_time        timestamp,
    last_modify_id     bigint,
    last_modify_time   timestamp,
    version            int    not null default 0,
    dr                 int    not null default 0,
    tenant_id          bigint
);

create unique index if not exists uk_user_dim_value_tenant
    on sys_user_dimension_permission (user_id, dimension_value_id, tenant_id);
create index if not exists idx_user_dim_perm_user_id on sys_user_dimension_permission (user_id);
create index if not exists idx_user_dim_perm_dim_id on sys_user_dimension_permission (dimension_id);
create index if not exists idx_user_dim_perm_value_id on sys_user_dimension_permission (dimension_value_id);

comment on table sys_user_dimension_permission is '用户维度值权限表';
comment on column sys_user_dimension_permission.user_id is '用户ID';
comment on column sys_user_dimension_permission.dimension_id is '维度ID';
comment on column sys_user_dimension_permission.dimension_value_id is '维度值ID';

create table if not exists sys_dimension_operation_log
(
    id               bigint      not null primary key,
    operation_type   int         not null,
    target_type      varchar(50) not null,
    target_id        bigint,
    target_name      varchar(200),
    operation_detail varchar(2000),
    operator_id      bigint,
    operator_name    varchar(100),
    tenant_id        bigint,
    client_ip        varchar(50),
    create_id        bigint,
    create_time      timestamp
);

create index if not exists idx_dim_op_log_operator on sys_dimension_operation_log (operator_id);
create index if not exists idx_dim_op_log_type on sys_dimension_operation_log (operation_type);
create index if not exists idx_dim_op_log_target on sys_dimension_operation_log (target_type, target_id);
create index if not exists idx_dim_op_log_time on sys_dimension_operation_log (create_time);

comment on table sys_dimension_operation_log is '维度操作日志表';
comment on column sys_dimension_operation_log.operation_type is '操作类型（0新增 1修改 2删除 3导入 4导出 5授权 6撤销授权 7批量授权 8批量撤销授权）';
comment on column sys_dimension_operation_log.target_type is '操作目标类型（DIMENSION/DIMENSION_VALUE/PERMISSION）';
comment on column sys_dimension_operation_log.target_id is '操作目标ID';
comment on column sys_dimension_operation_log.target_name is '操作目标名称';
comment on column sys_dimension_operation_log.operation_detail is '操作详情';
comment on column sys_dimension_operation_log.operator_id is '操作用户ID';
comment on column sys_dimension_operation_log.operator_name is '操作用户名称';
comment on column sys_dimension_operation_log.client_ip is '客户端IP';

-- =============================================================================
-- 7. 外键约束
-- =============================================================================

alter table if exists sys_audit_logs
    add constraint FKl54ywf9ll4yne7saxr1ongxp8 foreign key (create_id) references sys_user;
alter table if exists sys_org_user
    add constraint FK9w2kut71bao182brra0tvc26e foreign key (org_id) references sys_organization;
alter table if exists sys_org_user
    add constraint FKhg7pjxss6bitqx3sfyrlwex15 foreign key (user_id) references sys_user;
alter table if exists sys_organization
    add constraint FKc50ghw3gv37epedfra5n124xg foreign key (parent_id) references sys_organization;
alter table if exists sys_permissions
    add constraint FKlh7m7bbwy67ln2juc7g06mb48 foreign key (role_id) references sys_role;
alter table if exists sys_role
    add constraint FKg1a1ww5jjydcbfdbjdnjrk6us foreign key (create_id) references sys_user;
alter table if exists sys_tenant
    add constraint FKpuc0v5ufbpc69aapoxwcrabht foreign key (edition_id) references sys_edition;
alter table if exists sys_user_role
    add constraint FKhh52n8vd4ny9ff4x9fb8v65qx foreign key (role_id) references sys_role;
alter table if exists sys_user_role
    add constraint FKb40xxfch70f5qnyfw8yme1n1s foreign key (user_id) references sys_user;
alter table if exists sys_todo_permissions
    add constraint FKl3is2wfcsg1e2myefpxttldpw foreign key (todo_id) references sys_todos;
alter table if exists sys_station_user
    add constraint FK9w2kut71bao182brra0tvssuo foreign key (station_id) references sys_station;
alter table if exists sys_station_user
    add constraint FKhg7pjxss6bitqx3sfyrlwssuu foreign key (user_id) references sys_user;

-- =============================================================================
-- 8. 索引
-- =============================================================================

create index if not exists index_syslog_tenantid on sys_audit_logs (tenant_id);
create index if not exists index_permission_tenantid on sys_permissions (tenant_id);
create index if not exists index_feature_tenantid on sys_feature_value (tenant_id);
create index if not exists index_todo_tenantid on sys_todos (tenant_id);
create index if not exists index_user_tenantid on sys_user (tenant_id);
create index if not exists index_role_tenantid on sys_role (tenant_id);
create index if not exists index_org_tenantid on sys_organization (tenant_id);

create index if not exists index_org_path on sys_organization (path);
create index if not exists index_todos_orgid on sys_todos (org_id);
create index if not exists index_tenant_permissions_editionid on sys_tenant_permissions (edition_id);
create unique index if not exists userWxRelationUserIdAppId on user_wx_relation (user_id, app_id);
create index if not exists userFingerprintUserId on user_fingerprint (user_id);
create index if not exists idx_common_favorite on common_favorite (tenant_id, type);
create index if not exists dashboardZoneClassifyId on dashboard_zone (classify_id);
create index if not exists dashboardZoneItemRefId on dashboard_zone_item_ref (zone_id);
create index if not exists index_todo_id on sys_todo_read (todo_id);
create index if not exists index_user_id on sys_todo_read (user_id);
create index if not exists index_sys_permissions_business_key on sys_permissions (business_key);

create unique index if not exists index_registry_service_service_id on sys_registry_service (service_id);
create index if not exists index_registry_release_identity_lookup
    on sys_registry_release (service_id, service_version, resource_version);
create index if not exists index_registry_release_service_status
    on sys_registry_release (service_id, status);
create index if not exists index_registry_release_status on sys_registry_release (status);
create index if not exists index_registry_resource_permission_code
    on sys_registry_resource (permission_code);
create index if not exists index_registry_resource_pending_permission_code
    on sys_registry_resource (pending_permission_code);
create index if not exists index_registry_resource_release_status
    on sys_registry_resource (release_id, status);
create unique index if not exists index_registry_permission_code on sys_registry_permission (code);
create index if not exists index_registry_permission_status on sys_registry_permission (status);
create unique index if not exists uk_registry_rebind_candidate_route
    on sys_registry_rebind_request (candidate_release_id, http_method, path, new_permission_code);
create index if not exists index_registry_rebind_status on sys_registry_rebind_request (status);
create index if not exists index_registry_rebind_service_status
    on sys_registry_rebind_request (service_id, status);
create index if not exists index_authz_outbox_status_retry
    on sys_authz_outbox_event (status, next_retry_at);
create index if not exists index_authz_outbox_biz_key on sys_authz_outbox_event (biz_key);
create index if not exists index_authz_outbox_claim
    on sys_authz_outbox_event (status, next_retry_at, lease_until);
create unique index if not exists uk_authz_role_version_scope_role
    on sys_authz_role_version (tenant_scope, role_id);
create unique index if not exists uk_authz_subject_version_scope_user
    on sys_authz_subject_version (tenant_scope, user_id);

-- =============================================================================
-- 9. 种子数据与历史数据回填
-- =============================================================================

insert into sys_user (id, dr, version, user_name, admin, active, password, phone_confirmed,
                      email_confirmed, name, create_time)
values (3, 0, 1, 'admin', true, true, '$2a$10$6wESxWlkf6uW17.J1zyUauxM/sS6LlAlMhvT9Agv7C829KWs1NjuS',
        true, true, '管理员', now());

-- 原 R__202105250001：收藏默认公开
update common_favorite set is_public = true where is_public is null;

-- 原 R__202109090001：清理旧仪表盘授权数据
delete from dashboard_premission;

-- 原 R__202303090001 / R__202312110001：存量数据默认值回填
update sys_user set user_status = 'OnJob' where sys_user.user_status is null;
update sys_user set user_type = 'INNER' where sys_user.user_type is null;
update sys_organization set type = 'INNER' where sys_organization.type is null;

-- =============================================================================
-- 10. 框架公共表（每个模块独立库都需要）
-- =============================================================================

create table if not exists sys_id_worker
(
    id               varchar(255) not null,
    last_update_time timestamp,
    module           varchar(255),
    version          int4         not null,
    primary key (id)
);

create table if not exists sys_id_worker_detail
(
    id               varchar(255) not null,
    data_center_id   int8         not null,
    ip               varchar(255),
    last_update_time timestamp,
    port             varchar(255),
    worker_id        int8         not null,
    module_info_id   varchar(255) not null,
    primary key (id)
);

alter table if exists sys_id_worker drop constraint if exists UKtfprp4oo4dr3qoporhmdqrjf5;
alter table if exists sys_id_worker
    add constraint UKtfprp4oo4dr3qoporhmdqrjf5 unique (module);

alter table if exists sys_id_worker_detail drop constraint if exists FKdwtwtfb7amk1d96pgmknau460;
alter table if exists sys_id_worker_detail
    add constraint FKdwtwtfb7amk1d96pgmknau460 foreign key (module_info_id) references sys_id_worker;

create table if not exists public.undo_log
(
    id            SERIAL       NOT NULL,
    branch_id     BIGINT       NOT NULL,
    xid           VARCHAR(100) NOT NULL,
    context       VARCHAR(128) NOT NULL,
    rollback_info BYTEA        NOT NULL,
    log_status    INT          NOT NULL,
    log_created   TIMESTAMP(0) NOT NULL,
    log_modified  TIMESTAMP(0) NOT NULL,
    CONSTRAINT pk_undo_log PRIMARY KEY (id),
    CONSTRAINT ux_undo_log UNIQUE (xid, branch_id)
);

CREATE SEQUENCE IF NOT EXISTS undo_log_id_seq INCREMENT BY 1 MINVALUE 1;

create table if not exists sys_local_message
(
    id                 int8         not null,
    create_id          int8,
    create_time        timestamp    not null,
    dr                 int4,
    last_modify_id     int8,
    last_modify_time   timestamp,
    tenant_id          int8,
    version            int4,
    message_id         varchar(64)  not null,
    topic              varchar(255) not null,
    tag                varchar(64)  not null,
    biz_key            varchar(320),
    message_key        varchar(255),
    payload_type       varchar(512) not null,
    payload            text         not null,
    headers            text,
    trace_id           varchar(64),
    status             varchar(16)  not null,
    attempts           int4         not null default 0,
    next_retry_at      timestamp,
    lease_owner        varchar(128),
    lease_until        timestamp,
    broker_msg_id      varchar(128),
    broker_status      varchar(64),
    last_error         varchar(1000),
    sent_at            timestamp,
    primary key (id)
);

create unique index if not exists uk_local_message_message_id
    on sys_local_message (message_id);
create index if not exists index_local_message_status_retry
    on sys_local_message (status, next_retry_at);
create index if not exists index_local_message_tag_time
    on sys_local_message (tag, create_time);
