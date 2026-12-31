INSERT INTO roles
VALUES ('ADMIN'),
       ('EMPLOYEE'),
       ('CUSTOMER');

INSERT INTO permissions
VALUES ('user.manage'),
       ('customer.manage'),
       ('product.manage'),
       ('invoice.read'),
       ('invoice.write'),
       ('invoice.issue'),
       ('invoice.cancel'),
       ('payment.read'),
       ('payment.record'),
       ('payment.reverse'),
       ('portal.access');

INSERT INTO role_permissions
SELECT 'ADMIN', code
FROM permissions
WHERE code <> 'portal.access';

INSERT INTO role_permissions
SELECT 'EMPLOYEE', code
FROM permissions
WHERE code NOT IN ('portal.access', 'user.manage', 'invoice.cancel', 'payment.reverse');

INSERT INTO role_permissions
VALUES ('CUSTOMER', 'portal.access');