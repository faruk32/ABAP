CLASS zcl_latest_bed_handle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS: add_latest_bed_additional_save
      IMPORTING
        ls_Admission TYPE zipd_adm
        ls_discharge TYPE zipd_discharge OPTIONAL.
    CLASS-METHODS: add_latest_bed_entity_save
      IMPORTING
        ls_Admission TYPE zipd_adm
        ls_discharge TYPE zipd_discharge OPTIONAL.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_LATEST_BED_HANDLE IMPLEMENTATION.


  METHOD add_latest_bed_additional_save.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(timestamp) .
    CONVERT TIME STAMP timestamp TIME ZONE time_zone INTO DATE DATA(today).
    SELECT * FROM zipd_adm_pack_hd            "Admission Package
    WHERE patient_id = @ls_admission-patient_id
    AND adm_id = @ls_admission-adm_id
    INTO TABLE @DATA(lt_adm_pack).
    DATA: low_date  TYPE zipd_adm_pack_hd-dbillfrom,
          high_date TYPE zipd_adm_pack_hd-dbillfrom.

    SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
    WHERE patient_id = @ls_admission-patient_id
    AND adm_id = @ls_admission-adm_id
    INTO @DATA(lv_patbill_no).
    SELECT SINGLE ipd_bill FROM zipd_postingbill
    WHERE patient_id = @ls_admission-patient_id
    AND adm_id = @ls_admission-adm_id
    INTO @DATA(lv_pobill_no).

    IF lt_adm_pack IS NOT INITIAL.
      LOOP AT lt_adm_pack INTO DATA(ls_adm_pack).
        IF low_date IS INITIAL.
          IF ls_discharge IS NOT INITIAL.
            low_date = ls_discharge-zeffectdt.
          ELSE.
            low_date = today.
          ENDIF.
        ELSEIF high_date IS INITIAL.
          high_date = ls_admission-eff_date.
        ENDIF.

        IF  ls_adm_pack-dbillfrom LT low_date.
          low_date = ls_adm_pack-validfrom.
        ENDIF.
        IF  ls_adm_pack-dbillto GT high_date.
          high_date = ls_adm_pack-validto.
        ENDIF.

      ENDLOOP.
    ELSE.
      low_date = today.
      high_date = ls_admission-eff_date.

    ENDIF.
    DATA(lt_excl_dates) = zcl_adm_pack_billhead_gen=>collectdate(
                                                 adm_date = ls_Admission-eff_date
                                                 discharge_date = today
                                                 low_date = low_date
                                                 high_date = high_date ).

    SELECT  MAX( sl_no ) FROM zipd_bed_item
    WHERE adm_id = @ls_admission-adm_id
    AND patient_id = @ls_admission-patient_id
    INTO @DATA(max_slno).

    SELECT SINGLE * FROM zipd_bed_item
    WHERE adm_id = @ls_admission-adm_id
    AND patient_id = @ls_admission-patient_id
    AND sl_no = @max_slno
    INTO  @DATA(ls_max_ipd_bed_item).
    DATA: ls_ipd_bed_item TYPE zipd_bed_item,
          ls_ipd_bed      TYPE zipd_bed.
    ls_ipd_bed_item-adm_id = ls_admission-adm_id.
    ls_ipd_bed_item-patient_id = ls_admission-patient_id.
    ls_ipd_bed_item-sl_no = max_slno + 1.
    ls_ipd_bed_item-presentbedid = ls_max_ipd_bed_item-changablebedid.
    ls_ipd_bed_item-presentbed = ls_max_ipd_bed_item-changablebed.
    ls_ipd_bed_item-fromdt = ls_max_ipd_bed_item-todt.
    IF ls_discharge IS NOT INITIAL.
      ls_ipd_bed_item-todt = ls_discharge-Zeffectdt.
    ELSE.
      ls_ipd_bed_item-todt = today.
    ENDIF.

    ls_ipd_bed_item-noofdays = ls_ipd_bed_item-todt - ls_ipd_bed_item-fromdt.
    ls_ipd_bed_item-cuky_field = 'INR'.

    IF ls_ipd_bed_item-noofdays IS INITIAL.
      ls_ipd_bed_item-noofdays = 1.
    ENDIF.

    IF ls_admission-payerid IS NOT INITIAL.
      SELECT SINGLE * FROM zbed_master
      WHERE uhid = @ls_admission-payerid
      AND payer = @ls_admission-payer
      AND bedid = @ls_ipd_bed_item-presentbedid
      INTO @DATA(ls_rate).
    ENDIF.
    IF ls_rate IS INITIAL .
      SELECT SINGLE * FROM zbed_master
      WHERE uhid IS INITIAL
      AND payer = @ls_admission-payer
      AND bedid = @ls_ipd_bed_item-presentbedid
      INTO @ls_rate.
    ENDIF.

    ls_ipd_bed_item-charge = ls_rate-rate.
    ls_ipd_bed_item-rate = ls_rate-rate * ls_ipd_bed_item-noofdays.
    DATA: lv_bed_date TYPE zdate.
    IF ls_ipd_bed_item-todt IS NOT INITIAL.
      lv_bed_date = ls_ipd_bed_item-todt.
    ELSE.
      lv_bed_date = ls_ipd_bed_item-fromdt.
    ENDIF.
    DATA lv_excluded_days LIKE ls_ipd_bed_item-noofdays.
    lv_excluded_days = 0.
    DATA lt_collbed_dt LIKE lt_excl_dates.
    DATA ls_collbed_dt LIKE LINE OF lt_excl_dates.
    LOOP AT lt_excl_dates INTO DATA(ls_excl_date).
      IF ls_excl_date GE lv_bed_date AND ls_excl_date LE today.
        lv_excluded_days += 1.
        ls_collbed_dt = ls_excl_date.
        APPEND ls_collbed_dt TO lt_collbed_dt.
        CLEAR: ls_collbed_dt.
      ENDIF.
    ENDLOOP.
    IF ls_ipd_bed_item-presentbedid IS NOT INITIAL AND lv_excluded_days > 0.
      DATA ls_ratestruct TYPE zi_payer_bed_item.


      IF ls_admission-payerid  IS NOT INITIAL.
        SELECT SINGLE * FROM zi_payer_bed_item
        WHERE bedid = @ls_ipd_bed_item-presentbedid
        AND payer = @ls_admission-payer
        AND uhid = @ls_admission-payerid
        INTO @ls_ratestruct.
      ENDIF.
      IF ls_ratestruct IS INITIAL.
        SELECT SINGLE * FROM zi_payer_bed_item
          WHERE bedid = @ls_ipd_bed_item-presentbedid
          AND payer = @ls_admission-payer
          AND uhid IS INITIAL
          INTO @ls_ratestruct.
      ENDIF.
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " Adding One line to ZPATBH_BED Table
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      DATA: lt_zpatbh_bed TYPE TABLE OF zpatbh_bed,
            ls_zpatbh_bed TYPE zpatbh_bed.
      ls_zpatbh_bed-itmno         = 1.
      ls_zpatbh_bed-ipdbill       = lv_patbill_no.
      ls_zpatbh_bed-matnr         = ls_ipd_bed_item-presentbedid.
      ls_zpatbh_bed-patientid     = ls_admission-patient_id.
      ls_zpatbh_bed-admid         = ls_admission-adm_id.
      ls_zpatbh_bed-admissiondate = ls_admission-eff_date.

      ls_zpatbh_bed-currentdate   = lv_bed_date.
      ls_zpatbh_bed-billhead      = 'BED CHARGES'.
      ls_zpatbh_bed-subbillhead   = 'BED CHARGES'..
      ls_zpatbh_bed-cukyfield     = 'INR'.

      ls_zpatbh_bed-noofdays      = lv_excluded_days.
      IF ls_zpatbh_bed-noofdays IS INITIAL.
        ls_zpatbh_bed-noofdays = 1.
      ENDIF.
      ls_zpatbh_bed-matdesc       = ls_ipd_bed_item-presentbed.
      ls_zpatbh_bed-rate          = ls_ratestruct-rate.
      ls_zpatbh_bed-amount        = ls_ratestruct-rate * ls_zpatbh_bed-noofdays.
      ls_zpatbh_bed-cukyfield     = 'INR'.

      APPEND ls_zpatbh_bed TO lt_zpatbh_bed.
      CLEAR: ls_zpatbh_bed.
      SELECT * FROM zpatbh_bed
        WHERE patientid = @ls_admission-patient_id
        AND admid = @ls_admission-adm_id
        AND currentdate GE @lv_bed_date
        INTO TABLE @DATA(lt_patbh_bed_del).
      DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_del.
      MODIFY zpatbh_bed FROM TABLE @lt_zpatbh_bed .


      DATA: lt_zpobh_bed TYPE TABLE OF zpobh_bed,
            ls_zpobh_bed TYPE zpobh_bed.
      ls_zpobh_bed-itmno = 1.
      ls_zpobh_bed-ipdbill = lv_pobill_no.
      ls_zpobh_bed-matnr = ls_ipd_bed_item-presentbedid.
      ls_zpobh_bed-patientid = ls_admission-patient_id.
      ls_zpobh_bed-admid = ls_admission-adm_id.
*        ls_zpobh_bed-ipdbill = ls_patbillhead-ipd_bill.
      ls_zpobh_bed-admissiondate = ls_admission-eff_date.
*        ls_zpobh_bed-currentdate = ls_ipd_bed-fromdt. " changed by Rajib 17-03-2025
      ls_zpobh_bed-currentdate   = lv_bed_date.
      ls_zpobh_bed-billhead = 'BED CHARGES'.
      ls_zpobh_bed-subbillhead = 'BED CHARGES'.
      ls_zpobh_bed-cukyfield = 'INR'.
      ls_zpobh_bed-noofdays = lv_excluded_days.
      IF ls_zpobh_bed-noofdays IS INITIAL.
        ls_zpobh_bed-noofdays = 1.
      ENDIF.
      ls_zpobh_bed-matdesc = ls_ipd_bed_item-presentbed.
      ls_zpobh_bed-rate = ls_ratestruct-rate.
      ls_zpobh_bed-amount = ls_ratestruct-rate * ls_zpobh_bed-noofdays.
      ls_zpobh_bed-cukyfield = 'INR'.
      APPEND ls_zpobh_bed TO lt_zpobh_bed.
      CLEAR: ls_zpobh_bed.
      SELECT * FROM zpobh_bed
      WHERE patientid = @ls_admission-patient_id
      AND admid = @ls_admission-adm_id
      AND currentdate GE @lv_bed_date
      INTO TABLE @DATA(lt_pobh_bed_del).
      DELETE zpobh_bed FROM TABLE @lt_pobh_bed_del.
      MODIFY zpobh_bed FROM TABLE @lt_zpobh_bed .

      " Bill Head Item Patient """""""""""""""""""""""""""""""
      DATA : lt_patbill TYPE STANDARD TABLE OF zipd_fbill_hdr.
      DATA : lt_patbillhead TYPE STANDARD TABLE OF zbill_head_item.
      DATA : lt_patbillhead_del TYPE STANDARD TABLE OF zbill_head_item.
      DATA : lt_pobill TYPE STANDARD TABLE OF zipd_postingbill.
      DATA : lt_pobillhead TYPE STANDARD TABLE OF zipd_pobill_head.
      DATA : lt_pobillhead_del TYPE STANDARD TABLE OF zipd_pobill_head.

      SELECT SINGLE * FROM zbill_head_item
      WHERE bill_head = 'BED CHARGES'
      AND ipd_bill = @lv_patbill_no
      AND patient_id = @ls_admission-patient_id
      INTO @DATA(ls_patbillhead).
      APPEND ls_patbillhead TO lt_patbillhead.
      DATA(lv_oldbedcharges) = ls_patbillhead-net_amount.
      ls_patbillhead-ipd_bill = lv_pobill_no.
      ls_patbillhead-patient_id = ls_admission-patient_id.
      ls_patbillhead-bill_head = 'BED CHARGES'.
      ls_patbillhead-bill_subhead = 'BED CHARGES'.
      ls_patbillhead-cuky = 'INR'.

      IF ls_ratestruct IS NOT INITIAL.
        ls_patbillhead-amount     = ls_ratestruct-rate * lv_excluded_days.
        ls_patbillhead-net_amount = ls_ratestruct-rate  * lv_excluded_days.
      ENDIF.
      "create billhead patient / posting bill
      COLLECT ls_patbillhead INTO lt_patbillhead.

      " Bill Head Item Post """""""""""""""""""""""""""""""

      SELECT SINGLE * FROM zipd_pobill_head
        WHERE bill_head = 'BED CHARGES'
        AND ipd_bill = @lv_pobill_no
        AND patient_id = @ls_admission-patient_id
        INTO @DATA(ls_pobillhead).
      APPEND ls_pobillhead TO lt_pobillhead.

      ls_pobillhead-ipd_bill = lv_pobill_no.
      ls_pobillhead-patient_id = ls_admission-patient_id.

      ls_pobillhead-bill_head = 'BED CHARGES'.
      ls_pobillhead-bill_subhead = 'BED CHARGES'.
      ls_pobillhead-cuky = 'INR'.

      IF ls_ratestruct IS NOT INITIAL.
        ls_pobillhead-amount = ls_ratestruct-rate  * lv_excluded_days.
        ls_pobillhead-net_amount = ls_ratestruct-rate * lv_excluded_days.
      ENDIF.

      COLLECT ls_pobillhead INTO lt_pobillhead.
      MODIFY zbill_head_item FROM TABLE @lt_patbillhead.
      MODIFY zipd_pobill_head FROM TABLE @lt_pobillhead.
      MODIFY zipd_fbill_hdr FROM TABLE @lt_patbill .
      MODIFY zipd_postingbill FROM TABLE @lt_pobill .
      SELECT SUM( net_amount ) FROM zbill_head_item
        WHERE ipd_bill = @lv_pobill_no
        AND patient_id = @ls_admission-patient_id
        INTO @DATA(lv_gross_amt).
      lv_gross_amt = lv_gross_amt + ls_patbillhead-net_amount - lv_oldbedcharges.
      SELECT SINGLE * FROM zipd_fbill_hdr
        WHERE ipd_bill EQ @lv_pobill_no
        INTO @DATA(ls_patbill).
      SELECT SINGLE * FROM zipd_postingbill
        WHERE ipd_bill EQ @lv_pobill_no
        INTO @DATA(ls_pobill).
      ls_patbill-gross_amount =  lv_gross_amt .
      ls_patbill-befr_gross_amount =  lv_gross_amt .

      ls_pobill-gross_amount =  lv_gross_amt .
      ls_pobill-befr_gross_amount =  lv_gross_amt .

      MODIFY zipd_fbill_hdr FROM @ls_patbill.
      MODIFY zipd_postingbill FROM @ls_pobill.

    ENDIF.
  ENDMETHOD.


  METHOD add_latest_bed_entity_save.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    SELECT SINGLE * FROM zipd_adm WHERE
    adm_id = 'IPA4000505'
    AND patient_id = '1000300193'
    INTO @DATA(ls_admission).
    add_latest_bed_additional_save( ls_admission = ls_admission ).
  ENDMETHOD.
ENDCLASS.
