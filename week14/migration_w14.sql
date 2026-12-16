USE task_tracker_w13;

CREATE TABLE IF NOT EXISTS task_transfers (
    id BIGINT NOT NULL AUTO_INCREMENT,
    task_id BIGINT NOT NULL,
    from_project_id BIGINT NOT NULL,
    to_project_id BIGINT NOT NULL,
    note VARCHAR(255) NULL,
    transferred_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_task_transfers PRIMARY KEY (id),
    CONSTRAINT fk_tt_task FOREIGN KEY (task_id)
        REFERENCES tasks(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_tt_from_project FOREIGN KEY (from_project_id)
        REFERENCES projects(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT fk_tt_to_project FOREIGN KEY (to_project_id)
        REFERENCES projects(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT chk_tt_diff_projects CHECK (from_project_id <> to_project_id)
) ENGINE=InnoDB;