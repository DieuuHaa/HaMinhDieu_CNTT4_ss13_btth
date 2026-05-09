use  rikkeiclinicdb;
-- A phân tchs 
-- sự kiện: before insert trêb bảng Service_Usages
-- biến: v_actual_price, v_balance, v_status

-- B triển khai cpde 
delimiter //
create trigger AutoDeductWallet
before insert on Service_Usages
for each row
begin
    declare v_actual_price decimal(18,2);
    declare v_balance decimal(18,2);
    declare v_status varchar(20);

    select price
    into v_actual_price
    from Services
    where service_id = new.service_id;

    select balance, status
    into v_balance, v_status
    from Wallets
    where patient_id = new.patient_id;

    if v_status = 'Inactive' then
        signal sqlstate '45000'
        set message_text = 'Thất bại: Ví trả trước đang bị khóa';
    end if;

    if v_balance < v_actual_price then
        signal sqlstate '45000'
        set message_text = 'Thất bại: Số dư ví không đủ để thanh toán';
    end if;

    set new.actual_price = v_actual_price;

    update Wallets
    set balance = balance - v_actual_price
    where patient_id = new.patient_id;
end //

delimiter ;
-- kiểm thử 
-- 1
insert into Service_Usages (patient_id, service_id)
values (1, 1);
select * from Wallets where patient_id = 1;
-- 2 
insert into Service_Usages (patient_id, service_id)
values (3, 2);
-- 3
insert into Service_Usages (patient_id, service_id)
values (2, 1);