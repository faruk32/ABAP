CLASS lsc_zhims_i_ipd_discharge DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_discharge IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_bill_hdr TYPE TABLE OF zipd_fbill_hdr.
    DATA(lt_discharge_crt) = create-zhims_i_ipd_discharge.
    DATA(lt_discharge_del) = delete-zhims_i_ipd_discharge.
*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen(  ).
    IF lt_discharge_crt IS NOT INITIAL.
      DATA(ls_discharge) = lt_discharge_crt[ 1 ].
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_discharge-zadmissionid
      INTO @DATA(ls_admission).
    ENDIF.
    IF lt_discharge_del IS NOT INITIAL.
      DATA(ls_discharge_d) = lt_discharge_del[ 1 ].
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_discharge_d-zadmissionid
      INTO @ls_admission.
    ENDIF.
    IF ls_admission IS NOT INITIAL.

      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
      WHERE patient_id = @ls_admission-patient_id
      AND adm_id = @ls_admission-adm_id
      INTO @DATA(lv_bill_no). " IPD Bill

      SELECT * FROM zipd_adm_pack_hd            "Admission Package
      WHERE patient_id = @ls_admission-patient_id
      AND adm_id = @ls_admission-adm_id
      INTO TABLE @DATA(lt_adm_pack).
      DATA: low_date  TYPE zipd_adm_pack_hd-dbillfrom,
            high_date TYPE zipd_adm_pack_hd-dbillfrom.

      IF lt_adm_pack IS NOT INITIAL.
        LOOP AT lt_adm_pack INTO DATA(ls_adm_pack).
          IF low_date IS INITIAL.

            low_date = sys_date.
          ELSEIF high_date IS INITIAL.
            high_date = ls_admission-eff_date.
          ENDIF.

          IF  ls_adm_pack-dbillfrom LT low_date.
            low_date = ls_adm_pack-dbillfrom.
          ENDIF.
          IF  ls_adm_pack-dbillto GT high_date.
            high_date = ls_adm_pack-dbillto.
          ENDIF.

        ENDLOOP.
      ELSE.
        low_date = sys_date.
        high_date = ls_admission-eff_date.

      ENDIF.
      IF ls_discharge IS NOT INITIAL.
        DATA(lv_discharge_dt) = ls_discharge-zeffectdt.
      ELSE.
        lv_discharge_dt = sys_date.
      ENDIF.

      DATA(lt_excl_dates) = lo_billhead->collectdate(
                                                   adm_date = ls_admission-eff_date
                                                   discharge_date = lv_discharge_dt
                                                   low_date = low_date
                                                   high_date = high_date ).
    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " For Create

    IF lt_discharge_crt IS NOT INITIAL.
      DATA(ls_discharge_crt) = lt_discharge_crt[ 1 ].
      SELECT SINGLE * FROM zipd_fbill_hdr
      WHERE patient_id = @ls_discharge_crt-zpatientid
      AND adm_id = @ls_discharge_crt-zadmissionid
      INTO @DATA(ls_bill_hdr_crt).
      ls_bill_hdr_crt-status = 'DISCHARGE'.
*      ls_bill_hdr_crt-status = 'FINAL'.
      CLEAR: lt_bill_hdr[].
      APPEND ls_bill_hdr_crt TO lt_bill_hdr.
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " Calculating bed discharge during Create
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
      WHERE customerid = @ls_discharge_crt-zpatientid
      INTO @DATA(lv_loc).

      SELECT  MAX( sl_no ) FROM zipd_bed_item
      WHERE adm_id = @ls_discharge_crt-zadmissionid
      AND patient_id = @ls_discharge_crt-zpatientid
      INTO @DATA(max_slno).

      SELECT SINGLE * FROM zipd_bed_item
      WHERE adm_id = @ls_discharge_crt-zadmissionid
      AND patient_id = @ls_discharge_crt-zpatientid
      AND sl_no = @max_slno
      INTO  @DATA(ls_max_ipd_bed_item).
      DATA: ls_ipd_bed_item TYPE zipd_bed_item,
            ls_ipd_bed      TYPE zipd_bed.
*      SELECT * FROM zipd_bed_item
*      WHERE adm_id = @ls_discharge_crt-Zadmissionid
*      AND patient_id = @ls_discharge_crt-Zpatientid
*      INTO  @DATA(ls_dis_summ).
      ls_ipd_bed_item-adm_id = ls_discharge_crt-zadmissionid.
      ls_ipd_bed_item-patient_id = ls_discharge_crt-zpatientid.

      ls_ipd_bed_item-sl_no = max_slno + 1.
      IF max_slno = '3301'.
        ls_ipd_bed_item-fromdt = ls_max_ipd_bed_item-fromdt.
        ls_ipd_bed_item-presentbedid = ls_max_ipd_bed_item-presentbedid.
        ls_ipd_bed_item-presentbed = ls_max_ipd_bed_item-presentbed.
        ls_ipd_bed_item-pre_rate_typ = ls_max_ipd_bed_item-pre_rate_typ.
      ELSE.
        ls_ipd_bed_item-fromdt = ls_max_ipd_bed_item-todt.
        ls_ipd_bed_item-presentbedid = ls_max_ipd_bed_item-changablebedid.
        ls_ipd_bed_item-presentbed = ls_max_ipd_bed_item-changablebed.
        ls_ipd_bed_item-pre_rate_typ = ls_max_ipd_bed_item-chgbl_rate_typ.
      ENDIF.


******** ls_ipd_bed_item-todt = sysdate Changed to ls_discharge_crt-Zeffectdt.***************
*********Changed By CB9980000010 (Anannya Halder) 01.04.2025*********************************
      ls_ipd_bed_item-todt = ls_discharge_crt-zeffectdt.
      ls_ipd_bed_item-eff_time = ls_discharge_crt-Zeffecttime.                    "changed on 20.01.2026 for fetch efftive time in zipd_bed_item
*      ls_ipd_bed_item-eff_time = systime.

      IF ls_ipd_bed_item-todt = ls_ipd_bed_item-fromdt.      "Changed By Sudipta on 08.06.25
        ls_ipd_bed_item-noofdays = ls_ipd_bed_item-todt - ls_ipd_bed_item-fromdt.
        ls_ipd_bed_item-cuky_field = 'INR'.
      ELSE.
        ls_ipd_bed_item-noofdays = ( ls_ipd_bed_item-todt - ls_ipd_bed_item-fromdt ) + 1.
        ls_ipd_bed_item-cuky_field = 'INR'.
      ENDIF.
      IF ls_ipd_bed_item-noofdays IS INITIAL.
        ls_ipd_bed_item-noofdays = 1.
      ENDIF.

*      SELECT SINGLE * FROM zipd_adm
*      WHERE adm_id = @ls_discharge_crt-Zadmissionid
*      AND patient_id = @ls_discharge_crt-Zpatientid
*      INTO @DATA(ls_admission).

      DATA: lt_rate TYPE STANDARD TABLE OF c,
            ls_rate TYPE zipd_bed_item-rate.

      IF ls_ipd_bed_item-pre_rate_typ IS INITIAL.

        IF ls_admission-payerid IS NOT INITIAL.
          SELECT SINGLE rate FROM zbed_master
          WHERE uhid = @ls_admission-payerid
          AND payer = @ls_admission-payer
          AND bedid = @ls_ipd_bed_item-presentbedid
          AND validfo <= @ls_ipd_bed_item-Fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-Fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_rate.
        ENDIF.
        IF ls_rate IS INITIAL .
          SELECT SINGLE rate FROM zbed_master
          WHERE uhid IS INITIAL
          AND payer = @ls_admission-payer
          AND bedid = @ls_ipd_bed_item-presentbedid
          AND validfo <= @ls_ipd_bed_item-Fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-Fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_rate.
        ENDIF.

      ELSE.
        IF ls_admission-payerid IS NOT INITIAL.
          SELECT SINGLE rate FROM zbed_master
          WHERE uhid = @ls_admission-payerid
          AND payer = @ls_admission-payer
          AND bedid = @ls_ipd_bed_item-presentbedid
          AND ratetype = @ls_ipd_bed_item-pre_rate_typ
          AND validfo <= @ls_ipd_bed_item-Fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-Fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_rate.
        ENDIF.
        IF ls_rate IS INITIAL .
          SELECT SINGLE rate FROM zbed_master
          WHERE uhid IS INITIAL
          AND payer = @ls_admission-payer
          AND bedid = @ls_ipd_bed_item-presentbedid
          AND ratetype = @ls_ipd_bed_item-pre_rate_typ
          AND validfo <= @ls_ipd_bed_item-Fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-Fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_rate.
        ENDIF.
        IF ls_rate IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
          WHERE uhid = @ls_admission-payerid
          AND payer = @ls_admission-payer
*        AND bedid = @ls_ipd_bed_item-presentbedid
          AND ratetype = @ls_ipd_bed_item-pre_rate_typ
          AND validfo <= @ls_ipd_bed_item-Fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-Fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_rate.
        ENDIF.
        IF ls_rate IS INITIAL .
          SELECT SINGLE rate FROM zbed_master
          WHERE uhid IS INITIAL
          AND payer = @ls_admission-payer
*        AND bedid = @ls_ipd_bed_item-presentbedid
          AND ratetype = @ls_ipd_bed_item-pre_rate_typ
          AND validfo <= @ls_ipd_bed_item-Fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-Fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_rate.
        ENDIF.
      ENDIF.

*      ls_ipd_bed_item-charge = ls_rate-rate.
*      ls_ipd_bed_item-rate = ls_rate-rate * ls_ipd_bed_item-noofdays.

      ls_ipd_bed_item-charge = ls_rate.
      ls_ipd_bed_item-rate = ls_rate * ls_ipd_bed_item-noofdays.

      SELECT SINGLE * FROM zipd_bed
      WHERE patient_id =  @ls_admission-patient_id
      AND adm_id = @ls_admission-adm_id
      INTO @ls_ipd_bed.
      IF ls_ipd_bed_item-presentbedid IS NOT INITIAL.
        IF max_slno = '3301'.
          ls_ipd_bed-bednetamount =  ls_ipd_bed_item-charge * ls_ipd_bed_item-noofdays.
        ELSE.
          ls_ipd_bed-bednetamount = ls_ipd_bed-bednetamount + ls_ipd_bed_item-rate.
        ENDIF.
        MODIFY zipd_bed FROM @ls_ipd_bed.
        MODIFY zipd_bed_item FROM @ls_ipd_bed_item.
        """"""""""""IPD PATIENT/POSTING BILL ADJUST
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
        IF ls_discharge_crt-zeffectdt LE sys_date.
          DATA(last_date) =  ls_discharge_crt-zeffectdt.
        ELSE.
          last_date = sys_date.
        ENDIF.
        IF max_slno = '3301'.
          LOOP AT lt_excl_dates INTO DATA(ls_excl_date).
            IF ls_excl_date LT last_date.
              lv_excluded_days += 1.
              ls_collbed_dt = ls_excl_date.
              APPEND ls_collbed_dt TO lt_collbed_dt.
              CLEAR: ls_collbed_dt.
            ENDIF.
          ENDLOOP.
        ELSE.
          CLEAR: ls_excl_date.
          LOOP AT lt_excl_dates INTO ls_excl_date.
            IF ls_excl_date GE lv_bed_date AND ls_excl_date LE last_date.
              lv_excluded_days += 1.
              ls_collbed_dt = ls_excl_date.
              APPEND ls_collbed_dt TO lt_collbed_dt.
              CLEAR: ls_collbed_dt.
            ENDIF.
          ENDLOOP.
        ENDIF.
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
          ls_zpatbh_bed-ipdbill       = lv_bill_no.
          ls_zpatbh_bed-matnr         = ls_ipd_bed_item-presentbedid.
          ls_zpatbh_bed-patientid     = ls_admission-patient_id.
          ls_zpatbh_bed-admid         = ls_admission-adm_id.
          ls_zpatbh_bed-admissiondate = ls_admission-eff_date.
          IF max_slno  = '3301'.
            ls_zpatbh_bed-currentdate   = ls_admission-eff_date.
          ELSE.
            ls_zpatbh_bed-currentdate   = lv_bed_date.
          ENDIF.
          ls_zpatbh_bed-billhead      = 'BED CHARGES'.
          ls_zpatbh_bed-subbillhead   = 'BED CHARGES'..
          ls_zpatbh_bed-cukyfield     = 'INR'.

          ls_zpatbh_bed-noofdays      = lv_excluded_days.
          IF ls_zpatbh_bed-noofdays IS INITIAL.
            ls_zpatbh_bed-noofdays = 1.
          ENDIF.
          ls_zpatbh_bed-matdesc       = ls_ipd_bed_item-presentbed.
          ls_zpatbh_bed-rate          = ls_ratestruct-rate.
          ls_zpatbh_bed-amount        = ls_ratestruct-rate * lv_excluded_days.
          ls_zpatbh_bed-cukyfield     = 'INR'.

          APPEND ls_zpatbh_bed TO lt_zpatbh_bed.
          CLEAR: ls_zpatbh_bed.
          IF max_slno = '3301'.
            SELECT * FROM zpatbh_bed
            WHERE patientid = @ls_admission-patient_id
            AND admid = @ls_admission-adm_id
*            AND currentdate GE @lv_bed_date
            INTO TABLE @DATA(lt_patbh_bed_del).
          ELSE.
            SELECT * FROM zpatbh_bed
              WHERE patientid = @ls_admission-patient_id
              AND admid = @ls_admission-adm_id
              AND currentdate GE @lv_bed_date
              INTO TABLE @lt_patbh_bed_del.
          ENDIF.
          DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_del.
          MODIFY zpatbh_bed FROM TABLE @lt_zpatbh_bed .
*
*
*          DATA: lt_zpobh_bed TYPE TABLE OF zpobh_bed,
*                ls_zpobh_bed TYPE zpobh_bed.
*          ls_zpobh_bed-itmno = 1.
*          ls_zpobh_bed-ipdbill = lv_bill_no.
*          ls_zpobh_bed-matnr = ls_ipd_bed_item-presentbedid.
*          ls_zpobh_bed-patientid = ls_admission-patient_id.
*          ls_zpobh_bed-admid = ls_admission-adm_id.
**        ls_zpobh_bed-ipdbill = ls_patbillhead-ipd_bill.
*          ls_zpobh_bed-admissiondate = ls_admission-eff_date.
**        ls_zpobh_bed-currentdate = ls_ipd_bed-fromdt. " changed by Rajib 17-03-2025
*          ls_zpobh_bed-currentdate   = lv_bed_date.
*          ls_zpobh_bed-billhead = 'BED CHARGES'.
*          ls_zpobh_bed-subbillhead = 'BED CHARGES'.
*          ls_zpobh_bed-cukyfield = 'INR'.
*          ls_zpobh_bed-noofdays = lv_excluded_days.
*          IF ls_zpobh_bed-noofdays IS INITIAL.
*            ls_zpobh_bed-noofdays = 1.
*          ENDIF.
*          ls_zpobh_bed-matdesc = ls_ipd_bed_item-presentbed.
*          ls_zpobh_bed-rate = ls_ratestruct-rate.
*          ls_zpobh_bed-amount = ls_ratestruct-rate * ls_zpobh_bed-noofdays.
*          ls_zpobh_bed-cukyfield = 'INR'.
*          APPEND ls_zpobh_bed TO lt_zpobh_bed.
*          CLEAR: ls_zpobh_bed.
*          SELECT * FROM zpobh_bed
*          WHERE patientid = @ls_admission-patient_id
*          AND admid = @ls_admission-adm_id
**          AND currentdate GE @lv_bed_date
*          INTO TABLE @DATA(lt_pobh_bed_del).
*          DELETE zpobh_bed FROM TABLE @lt_pobh_bed_del.
*          lt_zpobh_bed = CORRESPONDING #( lt_zpatbh_bed ).
*          MODIFY zpobh_bed FROM TABLE @lt_zpobh_bed .

          " Bill Head Item Patient """""""""""""""""""""""""""""""
          DATA : lt_patbill TYPE STANDARD TABLE OF zipd_fbill_hdr.
          DATA : lt_patbillhead TYPE STANDARD TABLE OF zbill_head_item.
          DATA : lt_patbillhead_del TYPE STANDARD TABLE OF zbill_head_item.
          DATA : lt_pobill TYPE STANDARD TABLE OF zipd_postingbill.
          DATA : lt_pobillhead TYPE STANDARD TABLE OF zipd_pobill_head.
          DATA : lt_pobillhead_del TYPE STANDARD TABLE OF zipd_pobill_head.
*      DATA : ls_pobillhead TYPE  zipd_pobill_head.
*      ls_patbillhead-itm_no = 1.
          SELECT SINGLE * FROM zbill_head_item
          WHERE bill_head = 'BED CHARGES'
          AND ipd_bill = @lv_bill_no
          AND patient_id = @ls_admission-patient_id
          INTO @DATA(ls_patbillhead).
*          APPEND ls_patbillhead TO lt_patbillhead.
          IF max_slno <> '3301'.
            DATA(lv_oldbedcharges) = ls_patbillhead-net_amount.
          ENDIF.

          ls_patbillhead-ipd_bill = lv_bill_no.
          ls_patbillhead-patient_id = ls_admission-patient_id.
          ls_patbillhead-bill_head = 'BED CHARGES'.
          ls_patbillhead-bill_subhead = 'BED CHARGES'.
          ls_patbillhead-cuky = 'INR'.

          IF ls_ratestruct IS NOT INITIAL.
            ls_patbillhead-amount     = ls_ratestruct-rate * lv_excluded_days.
            ls_patbillhead-net_amount = ls_ratestruct-rate  * lv_excluded_days.
          ENDIF.
          "create billhead patient / posting bill
          IF max_slno = '3301'.
            APPEND ls_patbillhead TO lt_patbillhead.
          ELSE.
*            COLLECT ls_patbillhead INTO lt_patbillhead.
          ENDIF.
          " Bill Head Item Post """""""""""""""""""""""""""""""

          SELECT SINGLE * FROM zipd_pobill_head
            WHERE bill_head = 'BED CHARGES'
            AND ipd_bill = @lv_bill_no
            AND patient_id = @ls_admission-patient_id
            INTO @DATA(ls_pobillhead).
          APPEND ls_pobillhead TO lt_pobillhead.

          ls_pobillhead-ipd_bill = lv_bill_no.
          ls_pobillhead-patient_id = ls_admission-patient_id.

          ls_pobillhead-bill_head = 'BED CHARGES'.
          ls_pobillhead-bill_subhead = 'BED CHARGES'.
          ls_pobillhead-cuky = 'INR'.

          IF ls_ratestruct IS NOT INITIAL.
            ls_pobillhead-amount = ls_ratestruct-rate  * lv_excluded_days.
            ls_pobillhead-net_amount = ls_ratestruct-rate * lv_excluded_days.
          ENDIF.

*          COLLECT ls_pobillhead INTO lt_pobillhead.

*        DELETE zbill_head_item FROM TABLE @lt_patbillhead_del.
*        DELETE zipd_pobill_head FROM TABLE @lt_pobillhead_del.
          MODIFY zbill_head_item FROM TABLE @lt_patbillhead.
          MODIFY zipd_pobill_head FROM TABLE @lt_pobillhead.
          MODIFY zipd_fbill_hdr FROM TABLE @lt_patbill .
          MODIFY zipd_postingbill FROM TABLE @lt_pobill .
          SELECT SUM( net_amount ) FROM zbill_head_item
            WHERE ipd_bill = @lv_bill_no
            AND patient_id = @ls_admission-patient_id
            INTO @DATA(lv_gross_amt).
          lv_gross_amt = lv_gross_amt + ls_patbillhead-net_amount - lv_oldbedcharges.
          SELECT SINGLE * FROM zipd_fbill_hdr
            WHERE ipd_bill EQ @lv_bill_no
            INTO @DATA(ls_patbill).
          SELECT SINGLE * FROM zipd_postingbill
            WHERE ipd_bill EQ @lv_bill_no
            INTO @DATA(ls_pobill).
          ls_patbill-gross_amount =  lv_gross_amt .
          ls_patbill-befr_gross_amount =  lv_gross_amt .
*          APPEND ls_patbill TO lt_ipd_patbill.
*          CLEAR: ls_patbill.
          ls_pobill-gross_amount =  lv_gross_amt .
          ls_pobill-befr_gross_amount =  lv_gross_amt .
*          APPEND ls_pobill TO lt_ipd_pobill.
*          CLEAR: ls_pobill.
          MODIFY zipd_fbill_hdr FROM @ls_patbill.
          MODIFY zipd_postingbill FROM @ls_pobill.
          SELECT SINGLE * FROM zipd_bed
          WHERE adm_id = @ls_admission-adm_id
          AND patient_id = @ls_admission-patient_id
          INTO @DATA(ls_ipd_bed_hdr).
          IF max_slno = '3301'.
            ls_ipd_bed_hdr-bednetamount = ls_patbillhead-net_amount.
          ELSE.
            ls_ipd_bed_hdr-bednetamount += ls_patbillhead-net_amount.
          ENDIF.
          MODIFY zipd_bed FROM @ls_ipd_bed_hdr.

          """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        ENDIF.
      ENDIF.
    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " For Delete
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF lt_discharge_del IS NOT INITIAL.
      DATA(ls_discharge_del) = lt_discharge_del[ 1 ].
      SELECT SINGLE * FROM zipd_fbill_hdr
      WHERE patient_id = @ls_discharge_del-zpatientid
      AND adm_id = @ls_discharge_del-zadmissionid
      INTO @DATA(ls_bill_hdr_del).
      ls_bill_hdr_del-status = 'PROVISIONAL'.
      CLEAR: lt_bill_hdr[].
      APPEND ls_bill_hdr_del TO lt_bill_hdr.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " Calculating bed discharge during Delete
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      SELECT  MAX( sl_no ) FROM zipd_bed_item
        WHERE adm_id = @ls_discharge_del-zadmissionid
        AND patient_id = @ls_discharge_del-zpatientid
        INTO @max_slno.

      SELECT SINGLE * FROM zipd_bed_item
      WHERE adm_id = @ls_discharge_del-zadmissionid
      AND patient_id = @ls_discharge_del-zpatientid
      AND sl_no = @max_slno
      INTO  @ls_max_ipd_bed_item.
      SELECT COUNT( sl_no ) FROM zipd_bed_item
      WHERE adm_id = @ls_discharge_del-zadmissionid
      AND patient_id = @ls_discharge_del-zpatientid
      INTO @DATA(lv_rowcnt).
      IF ls_max_ipd_bed_item-changablebedid IS INITIAL.
        CLEAR: ls_ipd_bed_item.
        SELECT SINGLE * FROM zipd_bed
        WHERE adm_id =  @ls_discharge_del-zadmissionid
        AND patient_id = @ls_discharge_del-zpatientid
        INTO @ls_ipd_bed.
        ls_ipd_bed-bednetamount = ls_ipd_bed-bednetamount - ls_max_ipd_bed_item-rate.
        IF lv_rowcnt = 2.
          DATA(from_dt) = ls_max_ipd_bed_item-fromdt.
          DATA(to_dt) = sys_date.
          ls_ipd_bed-bednetamount = ls_max_ipd_bed_item-charge * ( to_dt - from_dt ).
        ENDIF.

        IF ls_max_ipd_bed_item-sl_no <> '3301'.
          DELETE zipd_bed_item FROM @ls_max_ipd_bed_item.
        ENDIF.
        MODIFY zipd_bed FROM @ls_ipd_bed.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Adjusting Patient Bill/ Posting bill
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        CLEAR: lt_patbh_bed_del.
        DATA(last_bed_fromdt) = ls_max_ipd_bed_item-fromdt.
        SELECT * FROM zpatbh_bed
        WHERE patientid = @ls_admission-patient_id
        AND admid = @ls_admission-adm_id
        AND currentdate GT @last_bed_fromdt
        INTO TABLE @lt_patbh_bed_del.
        DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_del.
*        ******** POSTING BILL
*        SELECT * FROM zpobh_bed
*        WHERE patientid = @ls_admission-patient_id
*        AND admid = @ls_admission-adm_id
*        AND currentdate GT @last_bed_fromdt
*        INTO TABLE @lt_pobh_bed_del.
*        DELETE zpobh_bed FROM TABLE @lt_pobh_bed_del.

        SELECT SUM( amount ) FROM @lt_patbh_bed_del AS pat_del INTO @DATA(lv_patamt).
*   ********** IPD PATIENT/POSTING BILL HDR
        SELECT SINGLE * FROM zipd_fbill_hdr WHERE patient_id = @ls_admission-patient_id
        INTO @DATA(ls_patipdbill).
*        SELECT SINGLE * FROM zipd_postingbill WHERE patient_id = @ls_admission-patient_id
*        INTO @DATA(ls_poipdbill).
        ls_patipdbill-gross_amount = ls_patipdbill-gross_amount - lv_patamt.
*        ls_poipdbill-gross_amount = ls_poipdbill-gross_amount - lv_patamt.

        ls_patipdbill-befr_gross_amount = ls_patipdbill-befr_gross_amount - lv_patamt.
*        ls_poipdbill-befr_gross_amount  = ls_poipdbill-befr_gross_amount  - lv_patamt.

        MODIFY zipd_fbill_hdr FROM @ls_patipdbill.
*        MODIFY zipd_postingbill FROM @ls_poipdbill.

*   ********** IPD PATIENT BILL HEAD
        SELECT SINGLE * FROM zbill_head_item
        WHERE patient_id = @ls_patipdbill-patient_id
        AND ipd_bill = @ls_patipdbill-ipd_bill
        AND bill_head = 'BED CHARGES'
        INTO @DATA(ls_patbillhead_item).
        ls_patbillhead_item-amount = ls_patbillhead_item-amount - lv_patamt.
        ls_patbillhead_item-net_amount = ls_patbillhead_item-net_amount - lv_patamt.
        MODIFY zbill_head_item FROM @ls_patbillhead_item.

**   ********** IPD POSTING BILL HDR
*        SELECT SINGLE * FROM zipd_pobill_head
*        WHERE patient_id = @ls_poipdbill-patient_id
*        AND ipd_bill = @ls_poipdbill-ipd_bill
*        AND bill_head = 'BED CHARGES'
*        INTO @DATA(ls_pobillhead_item).
*        ls_pobillhead_item-amount = ls_pobillhead_item-amount - lv_patamt.
*        ls_pobillhead_item-net_amount = ls_pobillhead_item-net_amount - lv_patamt.
*        MODIFY zipd_pobill_head FROM @ls_pobillhead_item.

      ENDIF.

    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " This is for status provisional/discharge final in Patient Bill
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF lt_bill_hdr IS NOT INITIAL.
      MODIFY zipd_fbill_hdr FROM TABLE @lt_bill_hdr.
    ENDIF.

    "------------------------------------------Bed Status After Reopen Bill---------------------
*    IF delete-zhims_i_ipd_discharge IS NOT INITIAL.
*      LOOP AT delete-zhims_i_ipd_discharge INTO DATA(ls_dis_del).
*
*        DATA: lt_adm_disw TYPE STANDARD TABLE OF zipd_adm,
*              ls_adm_disw TYPE zipd_adm.
*
*        SELECT SINGLE * FROM zipd_adm
*        WHERE adm_id = @ls_dis_del-zadmissionid
*        INTO @ls_adm_disw.
*
*        IF ls_adm_disw-diswflag IS NOT INITIAL.
*          ls_adm_disw-diswflag = ''.
*        ENDIF.
*
*        MODIFY zipd_adm FROM @ls_adm_disw.
*
*      ENDLOOP.
*
*    ENDIF.


    """""""""""""""""""""""""""""" Start Log Mechanism """"""""""""""""""""""""""""""
    DATA: lt_zipd_discharge            TYPE TABLE OF zipd_discharge,
          lt_zipd_discharge_log        TYPE TABLE OF zipd_dischrg_log,
          ls_zipd_discharge_log_update TYPE zipd_dischrg_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZOPD_DISC'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20,
          l_operation          TYPE c LENGTH 10.

    IF create-zhims_i_ipd_discharge IS NOT INITIAL.
      lt_zipd_discharge = CORRESPONDING #( create-zhims_i_ipd_discharge ).
      l_operation = 'CREATE'.
    ELSEIF update-zhims_i_ipd_discharge IS NOT INITIAL.
      lt_zipd_discharge = CORRESPONDING #( update-zhims_i_ipd_discharge ).
      l_operation = 'UPDATE'.
    ELSEIF delete-zhims_i_ipd_discharge IS NOT INITIAL.
      lt_zipd_discharge = CORRESPONDING #( delete-zhims_i_ipd_discharge ).
      l_operation = 'DELETE'.
      DATA(l_del) = 'X'.
    ENDIF.

    IF lt_zipd_discharge IS NOT INITIAL.

      TRY.

          DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).

          lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
                                                                                 iv_interval          = lv_interval
                                                                                 iv_quantity          = lv_quantity
*                                                                                       iv_ignore_buffer     = abap_true
*                                                                           iv_toyear   = lv_year
                                                                       IMPORTING ev_number            = lv_number
                                                                                 ev_returned_quantity = lv_returned_quantity
                                                                                ).
          SHIFT  lv_number LEFT DELETING LEADING '0'.
*          entity-opd_bill = |{ c_code }|  && |{ lv_number }| .
*          APPEND VALUE #( %cid = entity-%cid  %is_draft = entity-%is_draft %key = entity-%key )
*          TO mapped-zhims_i_opd_bill.

        CATCH cx_number_ranges INTO DATA(lr_error).

      ENDTRY.

      TRY.
          DATA(time_zone_local) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD ztime.
      CONVERT TIME STAMP systime TIME ZONE time_zone_local INTO TIME DATA(local_time).
      CONVERT TIME STAMP systime TIME ZONE time_zone_local INTO DATE DATA(local_date).

      LOOP AT lt_zipd_discharge INTO DATA(ls_zipd_discharge_log)
      GROUP BY (
                  client              = sy-mandt
                  logid               = lv_number
                  zadmissionid        = ls_zipd_discharge_log-zadmissionid
                  zpatientid          = ls_zipd_discharge_log-zpatientid
                  zdischargeid        = ls_zipd_discharge_log-zdischargeid
                  zpatientname        = ls_zipd_discharge_log-zpatientname
                  bedid               = ls_zipd_discharge_log-bedid
                  admdt               = ls_zipd_discharge_log-admdt
                  zgender             = ls_zipd_discharge_log-zgender
                  zdischargedesc      = ls_zipd_discharge_log-zdischargedesc
                  zdate               = ls_zipd_discharge_log-zdate
                  ztime               = ls_zipd_discharge_log-ztime
                  zeffectdt           = ls_zipd_discharge_log-zeffectdt
                  zeffecttime         = ls_zipd_discharge_log-zeffecttime
                  zcreatedby          = ls_zipd_discharge_log-zcreatedby
                  zcreatedat          = ls_zipd_discharge_log-zcreatedat
                  zchngdby            = ls_zipd_discharge_log-zchngdby
                  zchangedby          = sy-uname
                  zchangeat           = ztime
                  changing_operation  = l_operation
                  zlcllastchanged     = ls_zipd_discharge_log-zlcllastchanged
                  zlastchanged        = ls_zipd_discharge_log-zlastchanged )
                INTO ls_zipd_discharge_log_update.
        APPEND ls_zipd_discharge_log_update TO lt_zipd_discharge_log.
      ENDLOOP.

      IF lt_zipd_discharge_log IS NOT INITIAL.
        INSERT zipd_dischrg_log FROM TABLE @lt_zipd_discharge_log.
      ENDIF.
    ENDIF.

    """""""""""""""""""""""""""""" End Log Mechanism """"""""""""""""""""""""""""""


  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_discharge DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 200000000,
               c_max TYPE i VALUE 299999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_discharge RESULT result.
    METHODS setdatetime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_discharge~setdatetime.
*    METHODS updateipdbeditem FOR DETERMINE ON SAVE
*      IMPORTING keys FOR zhims_i_ipd_discharge~updateipdbeditem.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_discharge RESULT result.
    METHODS checkdischarge FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_discharge~checkdischarge.
    METHODS path_lab_api FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_discharge~path_lab_api.
    METHODS fetchadmdt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_discharge~fetchadmdt.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_discharge RESULT result.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_discharge~mandatory_field.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_discharge.

ENDCLASS.

CLASS lhc_zhims_i_ipd_discharge IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zipd_discharge FIELDS MAX( zdischargeid ) INTO @DATA(id_max).
    SELECT SINGLE FROM zipd_dischargedt FIELDS MAX( zdischargeid ) INTO @DATA(id_max1).

*    LOOP AT entities INTO DATA(entity).
*      IF id_max IS INITIAL.
*        id_max = c_min.
*      ELSE.
*        IF entity-%is_draft = if_abap_behv=>mk-on.
*          IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
*            id_max = id_max1.
*            id_max += 1.
*          ELSE.
*            id_max += 1.
*          ENDIF.
*        ELSE.
*          id_max += 1.
*        ENDIF.
*      ENDIF.
*
*      entity-zdischargeid = id_max.
**      APPEND CORRESPONDING #( entity )
*      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
*      TO mapped-zhims_i_ipd_discharge.
*    ENDLOOP.

    LOOP AT entities INTO DATA(entity).

      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF entity-%is_draft = if_abap_behv=>mk-on.
          IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
            id_max = id_max1.
            id_max += 1.
          ELSE.
            id_max += 1.
          ENDIF.
          entity-Zdischargeid = id_max .

          APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
      TO mapped-zhims_i_ipd_discharge.
        ELSE.
          DATA: lv_object TYPE c LENGTH 10  VALUE  'ZNR_DISCH'.
          DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
          DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
                lv_year     TYPE n LENGTH 4 VALUE 2025.

          DATA: lv_number            TYPE n LENGTH 20,
                lv_returned_quantity TYPE n LENGTH 20.

          TRY.

              DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).

              lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
                                                                                     iv_interval          = lv_interval
                                                                                     iv_quantity          = lv_quantity
*                                                                                       iv_ignore_buffer     = abap_true
*                                                                           iv_toyear   = lv_year
                                                                           IMPORTING ev_number            = lv_number
                                                                                     ev_returned_quantity = lv_returned_quantity
                                                                                    ).
              SHIFT  lv_number LEFT DELETING LEADING '0'.
              entity-Zdischargeid = lv_number .
              APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
              TO mapped-zhims_i_ipd_discharge.
            CATCH cx_number_ranges INTO DATA(lr_error).

          ENDTRY.
        ENDIF.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD setdatetime.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_discharge,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_discharge,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_discharge.
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).


    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
    ENTITY zhims_i_ipd_discharge  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(ipd_discharge)
     FAILED DATA(discharge_failed).

    MODIFY ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
   ENTITY zhims_i_ipd_discharge

   UPDATE
   FIELDS ( zdate ztime zeffectdt zeffecttime ) WITH
     VALUE #( FOR discharge IN ipd_discharge (

                   %key = discharge-%key
                   %is_draft = discharge-%is_draft

                   zdate = systime_date
                   ztime = systime_local
                   zeffectdt = systime_date
                   zeffecttime = systime_local
                %control = VALUE #(

                   zdate            = if_abap_behv=>mk-on
                   ztime            = if_abap_behv=>mk-on
                   zeffectdt        = if_abap_behv=>mk-on
                   zeffecttime      = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.
************************************** Anannya Halder 28-11-24*******************************






  ENDMETHOD.

*  METHOD createipdbed.
*  DATA: ls_bed_item   TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype.
*    DATA(obj_upd) = NEW zcl_ipd_bed_api_handler(  )  .
*    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
*  ENTITY zhims_i_ipd_discharge ALL FIELDS WITH
*  CORRESPONDING #( keys )
*  RESULT DATA(lt_summ).
*  LOOP AT lt_summ INTO DATA(ls_summ).
*        SELECT  MAX( sl_no ) FROM zipd_bed_item
*        WHERE adm_id = @ls_summ-Zadmissionid
*        AND patient_id = @ls_summ-Zpatientid
*        INTO @DATA(max_slno).
*
*        SELECT SINGLE * FROM zipd_bed_item
*        WHERE adm_id = @ls_summ-Zadmissionid
*        AND patient_id = @ls_summ-Zpatientid
*        AND sl_no = @max_slno
*        INTO  @DATA(ls_dis_summ).
*
*       ls_bed_item-patient_id       =  ls_dis_summ-patient_id       .
*       ls_bed_item-adm_id           =  ls_dis_summ-adm_id           .
*       ls_bed_item-todt             =  ls_summ-Zeffectdt            .
*       ls_bed_item-zlcllastchanged  =  ls_summ-zlcllastchanged  .
*       ls_bed_item-zlastchanged     =  ls_summ-zlastchanged     .
*
*TRY.
*    data(result)  = obj_upd->ipdbeditemcreate( ls_bed_item = ls_bed_item ).
*  CATCH cx_static_check.
*    "handle exception
*ENDTRY.
*
*  ENDLOOP.
*  ENDMETHOD.

*  METHOD updateipdbeditem.
*    DATA: ls_bed_item   TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype.
*    DATA(obj_upd) = NEW zcl_ipd_bed_api_handler(  )  .
*    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
*  ENTITY zhims_i_ipd_discharge ALL FIELDS WITH
*  CORRESPONDING #( keys )
*  RESULT DATA(lt_summ).
*    LOOP AT lt_summ INTO DATA(ls_summ).
*      SELECT  MAX( sl_no ) FROM zipd_bed_item
*      WHERE adm_id = @ls_summ-zadmissionid
*      AND patient_id = @ls_summ-zpatientid
*      AND presentbedid IS INITIAL
*      INTO @DATA(max_slno).
*
*      SELECT SINGLE * FROM zipd_bed_item
*      WHERE adm_id = @ls_summ-zadmissionid
*      AND patient_id = @ls_summ-zpatientid
*      AND sl_no = @max_slno
*      INTO  @DATA(ls_dis_summ).
*      ls_bed_item-patient_id       =  ls_dis_summ-patient_id       .
*      ls_bed_item-adm_id           =  ls_dis_summ-adm_id           .
*      ls_bed_item-sl_no            =  max_slno                     .
*      ls_bed_item-presentbed       =  ls_dis_summ-changablebed     .
*      ls_bed_item-presentbedid     =  ls_dis_summ-changablebedid   .
*      ls_bed_item-todt             =  ls_summ-zeffectdt            .
*      ls_bed_item-zlcllastchanged  =  ls_summ-zlcllastchanged      .
*      ls_bed_item-zlastchanged     =  ls_summ-zlastchanged         .
*
*      TRY.
*          DATA(result)  = obj_upd->ipdbeditemupdate( ls_bed_item = ls_bed_item ).
*        CATCH cx_static_check.
*          "handle exception
*      ENDTRY.
*
*    ENDLOOP.
*
*  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDDISH'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
*    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
*      IF ls_auth-updateflag = abap_true.
*        result-%update =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%update =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD checkdischarge.

    DATA report_error LIKE LINE OF reported-zhims_i_ipd_discharge.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_discharge.
    DATA error_name TYPE sxco_ad_object_name.

    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
    ENTITY zhims_i_ipd_discharge  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_discharge).

    LOOP AT it_discharge INTO DATA(ls_discharge).

      SELECT SINGLE * FROM zipd_discharge
      WHERE zpatientid = @ls_discharge-zpatientid
      AND zadmissionid = @ls_discharge-zadmissionid
      INTO @DATA(ls_predis).

      IF ls_predis-zdischargeid IS NOT INITIAL.
        failed_error-%key = ls_discharge-%key.
        report_error-%element-%field-zadmissionid = if_abap_behv=>mk-on.
        error_name =  'Admission No'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |ZADMISSIONID| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |{ ls_discharge-zadmissionid } is already discharged | ).
        APPEND report_error  TO reported-zhims_i_ipd_discharge.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_ipd_discharge.
        CLEAR: failed_error.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD path_lab_api.


    TYPES: BEGIN OF ty_path_lab,
             pcode            TYPE c LENGTH 10,
             title            TYPE c LENGTH 10,
             fname            TYPE c LENGTH 50,
             mname            TYPE c LENGTH 50,
             lname            TYPE c LENGTH 50,
             gender           TYPE c LENGTH 1,
             dateofbirth      TYPE c LENGTH 8,
             age              TYPE c LENGTH 4,
             age_unit         TYPE c LENGTH 10,
             mobile_no        TYPE c LENGTH 10,
             emailid          TYPE c LENGTH 100,
             address          TYPE c LENGTH 255,
             admissiondate    TYPE c LENGTH 8,
             dischargedate    TYPE c LENGTH 8,
             ipdopdno         TYPE zadm_id,
             bedno            TYPE zalloc_bed,
             underdoctor      TYPE c LENGTH 100,
             casehistory      TYPE c LENGTH 200,
             keyperson1name   TYPE c LENGTH 60,
             keyperson1mobile TYPE c LENGTH 10,
             keyperson2name   TYPE c LENGTH 60,
             keyperson2mobile TYPE c LENGTH 10,
             guardianname     TYPE c LENGTH 60,
             guardianmobile   TYPE c LENGTH 10,
             patienttype      TYPE c LENGTH 50,
             corporatename    TYPE c LENGTH 100,
             plant            TYPE c LENGTH 10,
           END OF ty_path_lab.

    TYPES: BEGIN OF ty_final,
             limsauthkey TYPE c LENGTH 13,
             data        TYPE ty_path_lab,
           END OF ty_final.

    DATA: wa_final TYPE ty_final.
    DATA: wa_path_lab TYPE ty_path_lab.

    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
      ENTITY zhims_i_ipd_discharge ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_final_lab).

    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_path_lab>).

      SELECT SINGLE *
                     FROM zpatient_reg
        WHERE customerid EQ @<fs_path_lab>-zpatientid INTO @DATA(wa_pat_reg).


      CONCATENATE wa_pat_reg-zstr_adr wa_pat_reg-zlocality wa_pat_reg-zps wa_pat_reg-zcity wa_pat_reg-zpin_code INTO wa_path_lab-address SEPARATED BY space.

      SELECT SINGLE *
      FROM zipd_adm WHERE patient_id = @<fs_path_lab>-zpatientid AND adm_id = @<fs_path_lab>-zadmissionid
      INTO @DATA(wa_adm).

      IF wa_pat_reg-zgender = 'MALE'.
        wa_path_lab-gender = 'M'.
      ELSEIF wa_pat_reg-zgender = 'FEMALE'.
        wa_path_lab-gender = 'F'.
      ENDIF.

      SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.

      wa_path_lab-pcode             = <fs_path_lab>-zpatientid.
      wa_path_lab-title             = wa_pat_reg-ztitle.
      wa_path_lab-fname             = wa_pat_reg-zfname.
      wa_path_lab-mname             = wa_pat_reg-zmname.
      wa_path_lab-lname             = wa_pat_reg-zlname.
      wa_path_lab-dateofbirth       = wa_pat_reg-zdob.
      wa_path_lab-age               = wa_pat_reg-zage.
      wa_path_lab-age_unit          = wa_pat_reg-zage_unit.
      wa_path_lab-mobile_no         = wa_pat_reg-zmob.
      wa_path_lab-emailid           = wa_pat_reg-zemail.
      wa_path_lab-admissiondate     = wa_adm-adm_date.
      wa_path_lab-dischargedate     = <fs_path_lab>-zeffectdt.
      wa_path_lab-ipdopdno          = <fs_path_lab>-zadmissionid.
      wa_path_lab-bedno             = wa_adm-alloc_bed.
      wa_path_lab-underdoctor       = wa_adm-adm_under.
      wa_path_lab-casehistory       = ''.
      CONCATENATE wa_adm-kp_fname wa_adm-kp_mname wa_adm-kp_lname INTO wa_path_lab-keyperson1name SEPARATED BY space.
      wa_path_lab-keyperson1mobile  = wa_adm-kp_phone.
      CONCATENATE wa_adm-kp2_fname wa_adm-kp2_mname wa_adm-kp2_lname INTO wa_path_lab-keyperson2name SEPARATED BY space.
      wa_path_lab-keyperson2mobile  = wa_adm-kp2_phone.
      CONCATENATE wa_adm-rel_fname wa_adm-rel_mname wa_adm-rel_lname INTO wa_path_lab-guardianname SEPARATED BY space.
      wa_path_lab-guardianmobile    = wa_adm-rel_mobile.
      wa_path_lab-patienttype       = wa_adm-payer.
      wa_path_lab-corporatename     = wa_adm-payeruhid.
      wa_path_lab-plant             = 'KL01'.


    ENDLOOP.


    wa_final-limsauthkey = 'HMSAh!Q1s74e'.
    MOVE-CORRESPONDING wa_path_lab TO wa_final-data.

    DATA lr_data_rcpt TYPE REF TO data.
    DATA: iv_xstring  TYPE xstring .
    DATA(ld_json) = /ui2/cl_json=>serialize( data = wa_final ).
    ld_json = /ui2/cl_json=>serialize( data          = wa_final
*                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                   format_output = abap_true ).

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    http_header_fields = VALUE #(
                                  ( name = if_web_http_header=>content_type value =  |application/json|  ) ).

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/PatientRegistration' ).

        "create HTTP client by destination
        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .


        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        lo_web_http_client->get_http_request( )->set_text( i_text = ld_json ).

        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
*    DATA(http_status_code)  = lo_web_http_client->get_http_request( )->get_status( ).
        DATA(response)  =  lo_web_http_client->get_http_request( )->get_text( ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
*       out->write( error ).
        "error handling
    ENDTRY.

*    SOC API
    TRY.
        "============================================================
        " STEP 1: Generate Token
        "============================================================

        DATA(lv_sys) = sy-sysid.
        DATA: l_token TYPE string,
              l_url   TYPE string.

        IF lv_sys = 'K2J'.
          l_token = 'https://sap-integration.desunhospital.com/api/sap-integration/generate-token'.
          l_url = 'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=DISCHARGE_PATIENT'.
        ELSE.
          l_token = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/generate-token'.
          l_url = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/patient-event?eventType=DISCHARGE_PATIENT'.
        ENDIF.

*    DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url(
*        'https://sap-integration.desunhospital.com/api/sap-integration/generate-token' ).
        DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url( l_token ).

        DATA(lo_token_client) = cl_web_http_client_manager=>create_by_http_destination(
            lo_token_destination ).

        DATA(lo_token_request) = lo_token_client->get_http_request( ).

        lo_token_request->set_header_fields( VALUE #(
            ( name = 'X-Webhook-Version'    value = 'v1' )
            ( name = 'Accept'               value = 'application/json' )
            ( name = 'X-Event-Source'       value = 'DESUN-HIS' )
            ( name = 'X-Request-Client-Id'  value = 'DESUN-WHK-20250618-000892-RCID' )
            ( name = 'X-Request-Secret-Id'  value = 'DESUN-WHK-20250618-000892-RSID' )
        ) ).

        DATA(lo_token_response) = lo_token_client->execute( if_web_http_client=>post ).

        DATA(lv_token_status) = lo_token_response->get_status( ).
        DATA(lv_token_body)   = lo_token_response->get_text( ).

*    out->write( |Token API Status: { lv_token_status-code }| ).
*    out->write( |Token Response: { lv_token_body }| ).

        lo_token_client->close( ).

        "============================================================
        " STEP 2: Extract Token - using FIND PCRE (modern, non-deprecated)
        "============================================================
        DATA lv_token     TYPE string.
        DATA lv_offset    TYPE i.
        DATA lv_length    TYPE i.

        FIND PCRE '"Token":"([^"]+)"'
          IN lv_token_body
          MATCH OFFSET lv_offset
          MATCH LENGTH lv_length
          SUBMATCHES lv_token.

        IF sy-subrc <> 0 OR lv_token IS INITIAL.
          DATA(ls_table) = VALUE zapi_data_log(
              timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
              createdby = sy-uname
              url       = 'TOKEN'
              value     = ''
              status    = lv_token_status-code
              message   = 'ERROR: Could not extract token from response!'
          ).

*        out->write( 'ERROR: Could not extract token from response!' ).
        ELSE.
*        out->write( |Extracted Token: { lv_token }| ).

*        "============================================================
*        " STEP 3: Task a new Request using Token
*        "============================================================

*          DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*              'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=DISCHARGE_PATIENT' ).
          DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url( l_url ).

          DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
              lo_task_destination ).

          DATA(lo_task_request) = lo_task_client->get_http_request( ).

          lo_task_request->set_header_fields( VALUE #(
              ( name = 'Content-Type'   value = 'application/json' )
              ( name = 'Authorization'  value = |Bearer { lv_token }| )
          ) ).

          READ TABLE it_final_lab ASSIGNING <fs_path_lab> INDEX 1.
          DATA(lv_date) = |{ <fs_path_lab>-Zeffectdt+6(2) }-{ <fs_path_lab>-Zeffectdt+4(2) }-{ <fs_path_lab>-Zeffectdt+2(2) }|.
          DATA(lv_payload) = `[` &&
            `{` &&
              `"ITEM":"DISCHARGE_PATIENT",` &&
              `"UHID":"` && <fs_path_lab>-Zpatientid && `",` &&
              `"EPISODE_ID":"` && <fs_path_lab>-Zadmissionid && `",` &&
              `"DISCHARGE_DATE":"` && lv_date && `",` &&
              `"DISCHARGE_TIME":"` && <fs_path_lab>-Zeffecttime && `",` &&
              `"BILL_NUMBER":""` &&
            `}` &&
          `]`.

          lo_task_request->set_text( lv_payload ).

          DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).

          DATA(lv_task_status) = lo_task_response->get_status( ).
          DATA(lv_task_body)   = lo_task_response->get_text( ).

*        out->write( |Task API Status: { lv_task_status-code }| ).
*        out->write( |Task Response: { lv_task_body }| ).

          lo_task_client->close( ).

          ls_table = VALUE zapi_data_log(
            timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
            createdby = sy-uname
            url       = 'DISCHARGE_PATIENT'
            value     = lv_payload
            status    = lv_task_status-code
            message   = 'SUCCESS'
          ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_root).
        ls_table = VALUE zapi_data_log(
          timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
          createdby = sy-uname
          url       = 'NEW_PATIENT_ADMIT'
          value     = lv_payload
          status    = lv_task_status-code
          message   = |ERROR: { lx_root->get_longtext( ) }|
        ).
*    out->write( |ERROR: { lx_root->get_longtext( ) }| ).
    ENDTRY.

*  INSERT zapi_data_log FROM @ls_table.
*    EOC API

  ENDMETHOD.

  METHOD fetchadmdt.

*  READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
*    ENTITY zhims_i_ipd_discharge
*    ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(it_disch).
*
*    LOOP AT it_disch INTO DATA(ls_disch).
*      SELECT SINGLE adm_date FROM zipd_adm
*      WHERE patient_id = @ls_disch-Zpatientid
*      AND adm_id = @ls_disch-Zadmissionid
*      INTO @DATA(lv_date).
*
*      MODIFY ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
*        ENTITY zhims_i_ipd_discharge
*        UPDATE FIELDS ( Admdt )
*        WITH VALUE #( (
*                           %key        = ls_disch-%key
*                           %is_draft   = ls_disch-%is_draft
*                           Admdt     = lv_date
*                           %control = VALUE #(
*
*                           Admdt   = if_abap_behv=>mk-on
*                     ) ) ) .
*
*    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
        ENTITY zhims_i_ipd_discharge ALL FIELDS WITH
        CORRESPONDING #( keys ) RESULT DATA(lt_disch).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDDISH'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT lt_disch INTO DATA(ls_disch).

      SELECT SINGLE * FROM zipd_disward
      WHERE
*        patientid = @ls_disch-zpatientid
       admissionid = @ls_disch-zadmissionid
*        AND dischargeid = @ls_disch-zdischargeid
      INTO @DATA(ls_disward).

      SELECT SINGLE status FROM zipd_fbill_hdr
      WHERE adm_id = @ls_disch-zadmissionid
      INTO @DATA(lv_status).

      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_disch-zadmissionid
      AND zdischargeid = @ls_disch-zdischargeid AND zpatientid = @ls_disch-zpatientid
      INTO @DATA(ls_disdb).
      APPEND VALUE #(
    %tky = ls_disch-%tky


   %action-edit  = COND #( WHEN (   ls_disward-diswardid IS INITIAL AND
                                   lv_status <> 'FINAL'
                                   AND ls_auth-updateflag = abap_true )
                                   OR ls_disdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN (   ls_disward-diswardid IS INITIAL
                                   AND ls_auth-updateflag = abap_true )
                                   OR ls_disdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN (   ls_disward-diswardid IS INITIAL
                                   AND ls_auth-deleteflag = abap_true )
                                   OR ls_disdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

      CLEAR: ls_disch, ls_disward, lv_status.

    ENDLOOP.
*    ENDIF.

  ENDMETHOD.

  METHOD mandatory_field.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_discharge.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_discharge.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_discharge IN LOCAL MODE
    ENTITY zhims_i_ipd_discharge
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_discharge
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_discharge.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_ipd_discharge.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
