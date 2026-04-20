CLASS zcl_adjustpayer_rate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
    METHODS adjustpayer_rate
      IMPORTING is_admission TYPE zipd_adm.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ADJUSTPAYER_RATE IMPLEMENTATION.


  METHOD adjustpayer_rate.
    DATA(lv_patient) = is_admission-patient_id.
    DATA(lv_admid) = is_admission-adm_id.

    SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
    WHERE customerid = @lv_patient
    INTO @DATA(lv_loc).

    SELECT SINGLE * FROM zipd_adm
    WHERE adm_id = @lv_admid
    AND patient_id = @lv_patient
    INTO @DATA(ls_admission_old).

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id = @lv_admid
    AND patient_id = @lv_patient
    INTO @DATA(ls_ipd_patbill).

    SELECT SINGLE * FROM zipd_postingbill
    WHERE adm_id = @lv_admid
    AND patient_id = @lv_patient
    INTO @DATA(ls_ipd_pobill).
    DATA(lv_bedid_old) = ls_admission_old-alloc_bed.
    DATA(lv_bed_old) = ls_admission_old-chgbl_bed_typ.
    DATA(lv_rate_typ_old) = ls_admission_old-chgbl_rate_typ.
    DATA(lv_payeruhid_old) = ls_admission_old-payerid.
    DATA(lv_payer_old) = ls_admission_old-payer.

    DATA(lv_payercat) = is_admission-payer.
    DATA(lv_payeruhid) = is_admission-payerid.
    DATA(lv_bedid_new) = is_admission-alloc_bed.
    DATA(lv_bed) = is_admission-chgbl_bed_typ.
    DATA(lv_rate_typ_new) = is_admission-chgbl_rate_typ.   "changed rate type on 30-0725
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone(  ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systimestamp).
    CONVERT TIME STAMP systimestamp TIME ZONE time_zone INTO DATE DATA(lv_date).
*    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).
    DATA: lv_charge       TYPE zhims_i_zipd_spr_item-charge,
          lv_cuky         TYPE zhims_i_zipd_spr_item-cukyfield,
          lv_spr_bedid    TYPE zhims_i_zipd_spr_item-bedno,
          lv_spr_bedtype  TYPE zhims_i_zipd_spr_item-bedtyp,
          lv_spr_ratetype TYPE zi_payer_bed_item-bedtype.

*********************************************17.02.2025******************************************************
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " DOCTOR
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA: ls_ipd_doc TYPE zipd_doctor.
    DATA: lt_ipd_doc TYPE TABLE OF zipd_doctor.

    DATA: lt_ipd_doc_item TYPE TABLE OF zipd_doc_item.
    DATA: ls_ipd_doc_item TYPE  zipd_doc_item.

    DATA: ls_docratetype TYPE zi_payer_bed_item-ratetype.

    IF lv_payercat IS NOT INITIAL.
      SELECT * FROM zipd_doc_item
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO TABLE @lt_ipd_doc_item.
      DATA: lv_netamt TYPE zamount.

      LOOP AT lt_ipd_doc_item ASSIGNING FIELD-SYMBOL(<ls_ipd_doc_item>).
        IF lv_payeruhid IS NOT INITIAL.
          SELECT SINGLE * FROM zdoc_payer_rate
          WHERE payer = @lv_payercat
          AND uhid = @lv_payeruhid
          AND docid = @<ls_ipd_doc_item>-doc_visit_id
          AND validfo <= @<ls_ipd_doc_item>-sdate             "changed for validate date range on 28.08.25
          AND validto >= @<ls_ipd_doc_item>-sdate
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @DATA(ls_payer_doc).
        ENDIF.
        IF ls_payer_doc IS INITIAL. "OR lv_payeruhid IS INITIAL".
          SELECT SINGLE * FROM zdoc_payer_rate
          WHERE payer = @lv_payercat
          AND uhid IS INITIAL
          AND docid = @<ls_ipd_doc_item>-doc_visit_id
          AND validfo <= @<ls_ipd_doc_item>-sdate             "changed for validate date range on 28.08.25
          AND validto >= @<ls_ipd_doc_item>-sdate
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_payer_doc.
        ENDIF.
        " when maintained payer uhid fetch intial data or payer uhiid is initial.

        " Finding Rate Type for bed
        IF lv_bedid_new NE lv_bedid_old. " Bedid gets Updated

          IF lv_rate_typ_new IS NOT INITIAL.
            ls_docratetype = lv_rate_typ_new.
          ELSE.

            SELECT SINGLE upper( ratetype ) FROM zbed_master     "comment by Sudipta
            WHERE bedid = @lv_bedid_new
            AND payer = @lv_payercat
            AND uhid = @lv_payeruhid
            INTO @ls_docratetype.
            IF ls_docratetype IS INITIAL.
              SELECT SINGLE upper( ratetype ) FROM zbed_master
              WHERE bedid = @lv_bedid_new
              AND payer = @lv_payercat
              AND uhid IS INITIAL
              INTO @ls_docratetype.
            ENDIF.
          ENDIF.

        ELSEIF lv_rate_typ_new NE lv_rate_typ_old.     "Rate type changed on 30.07.25

          ls_docratetype = lv_rate_typ_new.

        ELSE." Bedid is Unchanged but payer changed need to check bed transfer also

          SELECT MAX( sl_no ) FROM zipd_bed_item
                   WHERE adm_id = @lv_admid
                   AND patient_id = @lv_patient
                   AND ( todt GE @<ls_ipd_doc_item>-sdate OR todt LT @<ls_ipd_doc_item>-sdate )
                   AND fromdt LE @<ls_ipd_doc_item>-sdate
                   AND sl_no <> 3301
                   INTO @DATA(max_sl_doc).
          SELECT SINGLE * FROM zipd_bed_item
                  WHERE adm_id = @lv_admid
                  AND patient_id = @lv_patient
                  AND ( todt GE @<ls_ipd_doc_item>-sdate OR todt LT @<ls_ipd_doc_item>-sdate )
                  AND fromdt LE @<ls_ipd_doc_item>-sdate
                  AND sl_no = @max_sl_doc
                  INTO @DATA(ls_bed_doc). " bed details of zipd_bed for transfer check
          IF ls_bed_doc IS NOT INITIAL.

            IF ls_bed_doc-pre_rate_typ IS NOT INITIAL.
              ls_docratetype = ls_bed_doc-pre_rate_typ.
            ELSE.
              IF lv_payeruhid IS NOT INITIAL.
                SELECT SINGLE upper( ratetype ) FROM zbed_master
                WHERE bedid = @ls_bed_doc-presentbedid
                AND payer = @lv_payercat
                AND uhid  = @lv_payeruhid
                INTO @ls_docratetype. " getting rate type for doctor
              ENDIF.
              IF ls_docratetype IS INITIAL.
                SELECT SINGLE upper( ratetype ) FROM zbed_master
                WHERE bedid = @ls_bed_doc-presentbedid
                AND payer = @lv_payercat
                AND uhid  IS INITIAL
                INTO @ls_docratetype.
              ENDIF.

            ENDIF.
            " when maintained payer uhid fetch intial data or payer uhiid is initial.

          ELSE. "  No bed transfer has been done yet

            IF lv_rate_typ_new IS NOT INITIAL.
              ls_docratetype =  lv_rate_typ_new.
            ELSE.
              IF lv_payeruhid IS NOT INITIAL.
                SELECT SINGLE upper( ratetype ) FROM zbed_master
                WHERE bedid = @lv_bedid_new
                AND payer = @lv_payercat
                AND uhid  = @lv_payeruhid
                INTO @ls_docratetype.
              ENDIF.
              IF ls_docratetype IS INITIAL. "IF lv_payeruhid IS INITIAL OR
                SELECT SINGLE  upper( ratetype ) FROM zbed_master
                WHERE bedid = @lv_bedid_new
                AND payer = @lv_payercat
                AND uhid  IS INITIAL
                INTO @ls_docratetype.
              ENDIF.
            ENDIF.

          ENDIF.
        ENDIF.
        IF  ls_docratetype = 'ICU'.
          lv_charge = ls_payer_doc-icurate.
        ELSEIF ls_docratetype = 'GENERAL'.
          lv_charge = ls_payer_doc-rate.
        ELSEIF ls_docratetype = 'GENERAL CRIB'.
          lv_charge = ls_payer_doc-rate.
        ELSEIF ls_docratetype = 'GENERAL DAY CARE'.
          lv_charge = ls_payer_doc-rate.
        ELSEIF ls_docratetype = 'DAY CARE'.
          lv_charge = ls_payer_doc-exerate.
        ELSEIF ls_docratetype = 'DOUBLE ROOM'.
          lv_charge = ls_payer_doc-dourate.
        ELSEIF ls_docratetype = 'SINGLE ROOM'.
          lv_charge = ls_payer_doc-sinrate.
        ELSEIF ls_docratetype = 'SUITE'.
          lv_charge = ls_payer_doc-suirate.
        ELSEIF ls_docratetype = 'ISOLATED WARD'.
          lv_charge = ls_payer_doc-isorate.
          """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
        ELSEIF ls_docratetype = 'GENERAL ISOLATION'.
          lv_charge = ls_payer_doc-geisorate.
        ELSEIF ls_docratetype = 'PRIVATE ISOLATION'.
          lv_charge = ls_payer_doc-pvtisorate.
        ELSEIF ls_docratetype = 'NURSERY'.
          lv_charge = ls_payer_doc-nursrate.
        ELSEIF ls_docratetype = 'PAEDIATRIC WARD'.
          lv_charge = ls_payer_doc-paedwrdrate.
        ELSEIF ls_docratetype = 'PICU'.
          lv_charge = ls_payer_doc-picurate.
        ELSEIF ls_docratetype = 'NICU'.
          lv_charge = ls_payer_doc-nicurate.
        ELSEIF ls_docratetype = 'ICU LEVEL 1'.
          lv_charge = ls_payer_doc-iculrate.
        ELSEIF ls_docratetype = 'BURN UNIT'.
          lv_charge = ls_payer_doc-burnrate.
        ENDIF.
        <ls_ipd_doc_item>-charge = lv_charge.
        lv_netamt += lv_charge.
        CLEAR: ls_payer_doc, ls_docratetype.
      ENDLOOP.
      SELECT * FROM zipd_doc_item
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO TABLE @DATA(lt_ipd_doc_item_del).
      SELECT * FROM zipd_doctor
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO TABLE @DATA(lt_ipd_doctor_del).
      SELECT SINGLE * FROM zipd_doctor
         WHERE patient_id = @lv_patient
         AND adm_id = @lv_admid
         INTO @ls_ipd_doc.

      ls_ipd_doc-netamount = lv_netamt.
      ls_ipd_doc-payer = lv_payercat.
      ls_ipd_doc-payeruhid = lv_payeruhid.
      APPEND ls_ipd_doc TO lt_ipd_doc.

      DELETE zipd_doc_item FROM TABLE @lt_ipd_doc_item_del.
      DELETE zipd_doctor FROM TABLE @lt_ipd_doctor_del.
      MODIFY zipd_doctor FROM TABLE @lt_ipd_doc.
      MODIFY zipd_doc_item FROM TABLE @lt_ipd_doc_item.
      " For Patient Bill ZPATBH_DOC
      DATA: lt_patbh_doc_new TYPE TABLE OF zpatbh_doc,
            ls_patbh_doc_new TYPE zpatbh_doc.
      DATA: lt_pobh_doc_new TYPE TABLE OF zpobh_doc,
            ls_pobh_doc_new TYPE zpobh_doc.
      SELECT * FROM zpatbh_doc
      WHERE ipdbill = @ls_ipd_patbill-ipd_bill
      AND patientid = @lv_patient
      INTO TABLE @DATA(lt_patbh_doc_old).
      LOOP AT lt_patbh_doc_old INTO DATA(ls_patbh_doc_old).
        LOOP AT lt_ipd_doc_item INTO ls_ipd_doc_item.
          IF ls_ipd_doc_item-sdate = ls_patbh_doc_old-currentdate.
            MOVE-CORRESPONDING ls_patbh_doc_old TO ls_patbh_doc_new.
            ls_patbh_doc_new-rate = ls_ipd_doc_item-charge.
            ls_patbh_doc_new-payercat = lv_payercat.
            ls_patbh_doc_new-payername = is_admission-payeruhid.
            ls_patbh_doc_new-payeruhid = lv_payeruhid.
            ls_patbh_doc_new-cukyfield = 'INR'.
            APPEND ls_patbh_doc_new TO lt_patbh_doc_new.
            CLEAR: ls_patbh_doc_new.
          ENDIF.
        ENDLOOP.
      ENDLOOP.
      " For Posting Bill ZPOBH_DOC
      SELECT * FROM zpobh_doc
      WHERE ipdbill = @ls_ipd_patbill-ipd_bill
      AND patientid = @lv_patient
      INTO TABLE @DATA(lt_pobh_doc_old).
      lt_pobh_doc_new = CORRESPONDING #( lt_patbh_doc_new ).
      DELETE zpatbh_doc FROM TABLE @lt_patbh_doc_old.
      DELETE zpobh_doc FROM TABLE @lt_pobh_doc_old.
      MODIFY zpatbh_doc FROM TABLE @lt_patbh_doc_new.
      MODIFY zpobh_doc FROM TABLE @lt_pobh_doc_new.
    ENDIF.
*    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " BED
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA: ls_bedratetype TYPE zbed_master.
    DATA: lt_ipdbed TYPE TABLE OF zipd_bed.
    DATA: lt_ipdbed_item TYPE TABLE OF zipd_bed_item.
    DATA: lv_netamt3301 TYPE zamount.

*    IF lv_payercat IS NOT INITIAL AND lv_bedid_new IS NOT INITIAL. " commented bcz lv_payercat always not initial
    IF  lv_bedid_old <> lv_bedid_new . " Bed and payer Both chaged
      IF lv_payeruhid IS NOT INITIAL.
        SELECT SINGLE * FROM zbed_master
         WHERE payer = @lv_payercat
         AND uhid = @lv_payeruhid
         AND bedid = @lv_bedid_new
         AND upper( ratetype ) = @lv_rate_typ_new           "changed by sudipta 30.07.25
         AND validfo <= @is_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
         AND validto >= @is_admission-eff_date
         AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
         INTO @ls_bedratetype.
      ENDIF.
      IF ls_bedratetype IS INITIAL. "OR lv_payeruhid IS INITIAL.
        SELECT SINGLE * FROM zbed_master
         WHERE payer = @lv_payercat
         AND uhid IS INITIAL " Changed By Rajib 25-01-2025
         AND bedid = @lv_bedid_new
         AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
         AND validfo <= @is_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
         AND validto >= @is_admission-eff_date
         AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
         INTO @ls_bedratetype.
      ENDIF.

      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""Rate Type
      IF ls_bedratetype IS INITIAL.
        SELECT SINGLE * FROM zbed_master
         WHERE payer = @lv_payercat
         AND uhid = @lv_payeruhid
*         AND bedid = @lv_bedid_new
         AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
         AND validfo <= @is_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
         AND validto >= @is_admission-eff_date
         AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
         INTO @ls_bedratetype.
      ENDIF.
      IF ls_bedratetype IS INITIAL. "OR lv_payeruhid IS INITIAL.
        SELECT SINGLE * FROM zbed_master
         WHERE payer = @lv_payercat
         AND uhid IS INITIAL " Changed By Rajib 25-01-2025
*         AND bedid = @lv_bedid_new
         AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
         AND validfo <= @is_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
         AND validto >= @is_admission-eff_date
         AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
         INTO @ls_bedratetype.
      ENDIF.
      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

      SELECT SINGLE * FROM zipd_bed
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO @DATA(ls_ipd_bed).
      SELECT SINGLE * FROM zipd_bed_item
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO @DATA(ls_ipd_bed_item).

      SELECT SINGLE * FROM zbed_master_dtld
      WHERE bedid = @lv_bedid_new
      AND location = @lv_loc                               "Patient Location on 15.01.26
      INTO @DATA(ls_bed_dtld).
      "BED
      ls_ipd_bed-adm_id = lv_admid.
      ls_ipd_bed-patient_id = lv_patient.
*      ls_ipd_bed-bed_id = ls_bedratetype-bedid.
      ls_ipd_bed-bed_id = lv_bedid_new.
*      ls_ipd_bed-bed_type = ls_bed_dtld-bed_type.
*      ls_ipd_bed-bed_type = ls_bedratetype-bedtype.
      ls_ipd_bed-bed_type = lv_bed.                      " Changed for bed type on 26.08.25
      ls_ipd_bed-rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
      ls_ipd_bed-bednetamount = ls_bedratetype-rate.
      ls_ipd_bed-bdate = is_admission-eff_date.
      "BED ITEM
      ls_ipd_bed_item-adm_id = lv_admid.
      ls_ipd_bed_item-patient_id = lv_patient.
*      ls_ipd_bed_item-presentbedid = ls_bedratetype-bedid.
      ls_ipd_bed_item-presentbedid = lv_bedid_new.
*      ls_ipd_bed_item-presentbed = ls_bed_dtld-bed_type.
*      ls_ipd_bed_item-presentbed = ls_bedratetype-bedtype.
      ls_ipd_bed_item-presentbed = lv_bed.                  " Changed for bed type on 26.08.25
      ls_ipd_bed_item-pre_rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
      ls_ipd_bed_item-charge = ls_bedratetype-rate.
      ls_ipd_bed_item-fromdt = is_admission-eff_date.
      ls_ipd_bed_item-todt = lv_date.
      ls_ipd_bed_item-eff_time = is_admission-eff_time.              "changed by sudipta 15.01.26 for update effective time
      ls_ipd_bed_item-noofdays = lv_date - is_admission-eff_date.
      ls_ipd_bed_item-sl_no = 3301.
      ls_ipd_bed_item-cuky_field = 'INR'.
*      ls_ipd_bed_item-changablebedid = ls_bedratetype-bedid.
      ls_ipd_bed_item-changablebedid = lv_bedid_new.
*      ls_ipd_bed_item-changablebed = ls_bed_dtld-bed_type.
*      ls_ipd_bed_item-changablebed = ls_bedratetype-bedtype.
      ls_ipd_bed_item-changablebed = lv_bed.                        " Changed for bed type on 26.08.25
      ls_ipd_bed_item-chgbl_rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
      APPEND ls_ipd_bed_item TO lt_ipdbed_item.
      CLEAR: ls_ipd_bed_item.



*********************************************************************************************************************
    ELSEIF  lv_rate_typ_old <> lv_rate_typ_new . " rate type and payer Both chaged  on 30.07.25
      SELECT MAX( sl_no ) FROM zipd_bed_item
           WHERE adm_id = @lv_admid
           AND patient_id = @lv_patient
           AND sl_no <> 3301
           INTO @DATA(max_sl_bedno).
      SELECT SINGLE * FROM zipd_bed_item
              WHERE adm_id = @lv_admid
              AND patient_id = @lv_patient
              AND sl_no = @max_sl_bedno
              INTO @ls_ipd_bed_item.
      IF ls_ipd_bed_item IS NOT INITIAL AND ls_ipd_bed_item-presentbedid = lv_bedid_new.
        IF lv_payeruhid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master
           WHERE payer = @lv_payercat
           AND uhid = @lv_payeruhid
*         AND bedid = @lv_bedid_new
           AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
           AND validfo <= @ls_ipd_bed_item-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
           AND validto >= @ls_ipd_bed_item-fromdt
           AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
           INTO @ls_bedratetype.
        ENDIF.
        IF ls_bedratetype IS INITIAL. "OR lv_payeruhid IS INITIAL.
          SELECT SINGLE * FROM zbed_master
           WHERE payer = @lv_payercat
           AND uhid IS INITIAL " Changed By Rajib 25-01-2025
*         AND bedid = @lv_bedid_new
           AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
           AND validfo <= @ls_ipd_bed_item-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
           AND validto >= @ls_ipd_bed_item-fromdt
           AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
           INTO @ls_bedratetype.
        ENDIF.
      ELSE.
        IF lv_payeruhid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master
           WHERE payer = @lv_payercat
           AND uhid = @lv_payeruhid
*         AND bedid = @lv_bedid_new
           AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
           AND validfo <= @ls_ipd_bed_item-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
           AND validto >= @ls_ipd_bed_item-fromdt
           AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
           INTO @ls_bedratetype.
        ENDIF.
        IF ls_bedratetype IS INITIAL. "OR lv_payeruhid IS INITIAL.
          SELECT SINGLE * FROM zbed_master
           WHERE payer = @lv_payercat
           AND uhid IS INITIAL " Changed By Rajib 25-01-2025
*         AND bedid = @lv_bedid_new
           AND upper( ratetype ) = @lv_rate_typ_new    "changed by sudipta 30.07.25
           AND validfo <= @ls_ipd_bed_item-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
           AND validto >= @ls_ipd_bed_item-fromdt
           AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
           INTO @ls_bedratetype.
        ENDIF.
      ENDIF.
      SELECT SINGLE * FROM zipd_bed
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO @ls_ipd_bed.

      SELECT  * FROM zipd_bed_item
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO TABLE @lt_ipdbed_item.

      CLEAR: lv_charge, lv_netamt.
      LOOP AT lt_ipdbed_item ASSIGNING FIELD-SYMBOL(<ls_ipdrate_item>).
        SELECT SINGLE * FROM zbed_master WHERE
*        bedid = @<ls_ipdbed_item>-presentbedid
         payer = @lv_payercat
        AND uhid  = @lv_payeruhid
        AND upper( ratetype ) = @lv_rate_typ_new              "changed by sudipta 30.07.25
        AND validfo <= @<ls_ipdrate_item>-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
        AND validto >= @<ls_ipdrate_item>-fromdt
        AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
        INTO @ls_bedratetype.
        IF ls_bedratetype IS INITIAL .
          SELECT SINGLE * FROM zbed_master WHERE
*                bedid = @<ls_ipdbed_item>-presentbedid
                 payer = @lv_payercat
                AND uhid  IS INITIAL
                AND upper( ratetype ) = @lv_rate_typ_new
                AND validfo <= @<ls_ipdrate_item>-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
                AND validto >= @<ls_ipdrate_item>-fromdt
                AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
                INTO @ls_bedratetype.
        ENDIF.

        <ls_ipdrate_item>-charge = ls_bedratetype-rate.
        <ls_ipdrate_item>-noofdays = <ls_ipdrate_item>-todt - <ls_ipdrate_item>-fromdt.
        <ls_ipdrate_item>-rate = <ls_ipdrate_item>-noofdays  *  <ls_ipdrate_item>-charge.
        <ls_ipdrate_item>-cuky_field = 'INR'.
        IF <ls_ipdrate_item>-sl_no = '3301'.
          <ls_ipdrate_item>-pre_rate_typ = ls_bedratetype-ratetype.
          <ls_ipdrate_item>-presentbed = lv_bed.
          <ls_ipdrate_item>-chgbl_rate_typ = ls_bedratetype-ratetype.
          <ls_ipdrate_item>-changablebed = lv_bed.
          lv_netamt3301 = <ls_ipdrate_item>-rate.
        ELSE.
          <ls_ipdrate_item>-pre_rate_typ = ls_bedratetype-ratetype.
          <ls_ipdrate_item>-presentbed = lv_bed.
          lv_netamt += <ls_ipdrate_item>-rate.
        ENDIF.
      ENDLOOP.
      "BED
      ls_ipd_bed-adm_id = lv_admid.
      ls_ipd_bed-patient_id = lv_patient.
*      ls_ipd_bed-bed_id = ls_bedratetype-bedid.
      ls_ipd_bed-bed_type = lv_bed.
      ls_ipd_bed-rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
      ls_ipd_bed-bednetamount = ls_bedratetype-rate.
      ls_ipd_bed-bdate = is_admission-eff_date.
      "BED ITEM
*      ls_ipd_bed_item-adm_id = lv_admid.
*      ls_ipd_bed_item-patient_id = lv_patient.
*      ls_ipd_bed_item-presentbedid = ls_bedratetype-bedid.
*      ls_ipd_bed_item-presentbed = ls_bedratetype-bedtype.
*      ls_ipd_bed_item-pre_rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
*      ls_ipd_bed_item-charge = ls_bedratetype-rate.
*      ls_ipd_bed_item-fromdt = is_admission-eff_date.
*      ls_ipd_bed_item-todt = lv_date.
*      ls_ipd_bed_item-noofdays = lv_date - is_admission-eff_date.
*      ls_ipd_bed_item-sl_no = 3301.
*      ls_ipd_bed_item-cuky_field = 'INR'.
*      ls_ipd_bed_item-changablebedid = ls_bedratetype-bedid.
*      ls_ipd_bed_item-changablebed = ls_bedratetype-bedtype.
*      ls_ipd_bed_item-chgbl_rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
      APPEND ls_ipd_bed TO lt_ipdbed.
      CLEAR: ls_ipd_bed.

*********************************Changed Bed Type on 26.08.25 by Sudipta*********************************************
    ELSEIF lv_bed_old <> lv_bed.
      SELECT SINGLE * FROM zipd_bed
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO @ls_ipd_bed.

      SELECT  * FROM zipd_bed_item
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO TABLE @lt_ipdbed_item.

      LOOP AT lt_ipdbed_item ASSIGNING FIELD-SYMBOL(<ls_bedtype_item>).
        IF <ls_bedtype_item>-sl_no = '3301'.
          <ls_bedtype_item>-presentbed = lv_bed.
          <ls_bedtype_item>-changablebed = lv_bed.
        ELSE.
          <ls_bedtype_item>-pre_rate_typ = lv_bed.
        ENDIF.
      ENDLOOP.
      "BED
      ls_ipd_bed-adm_id = lv_admid.
      ls_ipd_bed-patient_id = lv_patient.
*      ls_ipd_bed-bed_id = ls_bedratetype-bedid.
*      ls_ipd_bed-bed_id = lv_bedid_new.
*      ls_ipd_bed-bed_type = ls_bed_dtld-bed_type.
      ls_ipd_bed-bed_type = lv_bed.
*      ls_ipd_bed-rate_typ = ls_bedratetype-ratetype.     "changed by sudipta 30.07.25
*      ls_ipd_bed-bednetamount = ls_bedratetype-rate.
*      ls_ipd_bed-bdate = is_admission-eff_date.

      APPEND ls_ipd_bed TO lt_ipdbed.
      CLEAR: ls_ipd_bed.


*********************************************************************************************************************


****************************************************************************************************************************
    ELSE. " " Bed not changed two case possible

      SELECT MAX( sl_no ) FROM zipd_bed_item
           WHERE adm_id = @lv_admid
           AND patient_id = @lv_patient
           AND sl_no <> 3301
           INTO @DATA(max_sl_bed).
      SELECT SINGLE * FROM zipd_bed_item
              WHERE adm_id = @lv_admid
              AND patient_id = @lv_patient
              AND sl_no = @max_sl_bed
              INTO @ls_ipd_bed_item.
      IF ls_ipd_bed_item IS NOT INITIAL. " " Existing beds But changed Payer details
        IF lv_payeruhid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_ipd_bed_item-presentbedid
          AND payer = @lv_payercat
          AND uhid  = @lv_payeruhid
          AND upper( ratetype ) = @ls_ipd_bed_item-pre_rate_typ  "changed by sudipta 30.07.25
          AND validfo <= @ls_ipd_bed_item-fromdt                 "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.
        IF ls_bedratetype IS INITIAL ."OR lv_payeruhid IS INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_ipd_bed_item-presentbedid
          AND payer = @lv_payercat
          AND uhid  IS INITIAL
          AND upper( ratetype ) = @ls_ipd_bed_item-pre_rate_typ "changed by sudipta 30.07.25
          AND validfo <= @ls_ipd_bed_item-fromdt                "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""Rate type
        IF ls_bedratetype IS INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE payer = @lv_payercat
*          AND bedid = @ls_ipd_bed_item-presentbedid
          AND uhid  = @lv_payeruhid
          AND upper( ratetype ) = @ls_ipd_bed_item-pre_rate_typ  "changed by sudipta 30.07.25
          AND validfo <= @ls_ipd_bed_item-fromdt                 "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.
        IF ls_bedratetype IS INITIAL ."OR lv_payeruhid IS INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE payer = @lv_payercat
*          AND bedid = @ls_ipd_bed_item-presentbedid
          AND uhid  IS INITIAL
          AND upper( ratetype ) = @ls_ipd_bed_item-pre_rate_typ "changed by sudipta 30.07.25
          AND validfo <= @ls_ipd_bed_item-fromdt                "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_ipd_bed_item-fromdt
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

      ELSE. " Existing Beds & Existing payers
        IF lv_payeruhid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_admission_old-alloc_bed
          AND payer = @lv_payercat
          AND uhid  = @lv_payeruhid
          AND upper( ratetype ) = @ls_admission_old-chgbl_rate_typ "changed by sudipta 30.07.25
          AND validfo <= @ls_admission_old-eff_date              "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_admission_old-eff_date
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.
        IF lv_payeruhid IS INITIAL. "OR ls_bedratetype IS INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_admission_old-alloc_bed
          AND payer = @lv_payercat
          AND uhid  IS INITIAL
          AND upper( ratetype ) = @ls_admission_old-chgbl_rate_typ "changed by sudipta 30.07.25
          AND validfo <= @ls_admission_old-eff_date             "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_admission_old-eff_date
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.

        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        IF ls_bedratetype IS INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE payer = @lv_payercat
*          AND bedid = @ls_admission_old-alloc_bed
          AND uhid  = @lv_payeruhid
          AND upper( ratetype ) = @ls_admission_old-chgbl_rate_typ "changed by sudipta 30.07.25
          AND validfo <= @ls_admission_old-eff_date             "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_admission_old-eff_date
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.
        IF ls_bedratetype IS INITIAL. "OR ls_bedratetype IS INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE payer = @lv_payercat
*          AND bedid = @ls_admission_old-alloc_bed
          AND uhid  IS INITIAL
          AND upper( ratetype ) = @ls_admission_old-chgbl_rate_typ "changed by sudipta 30.07.25
          AND validfo <= @ls_admission_old-eff_date             "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_admission_old-eff_date
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_bedratetype.
        ENDIF.
        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      ENDIF.

      SELECT SINGLE * FROM zipd_bed
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO @ls_ipd_bed.

      SELECT  * FROM zipd_bed_item
      WHERE patient_id = @lv_patient
      AND adm_id = @lv_admid
      INTO TABLE @lt_ipdbed_item.


      CLEAR: lv_charge, lv_netamt.
      LOOP AT lt_ipdbed_item ASSIGNING FIELD-SYMBOL(<ls_ipdbed_item>).
*      IF  ls_bedratetype = 'ICU'.
*        lv_charge = ls_bedratetype-rate.
*      ELSEIF ls_bedratetype = 'GENERAL'.
*        lv_charge = ls_bedratetype-rate.
*      ELSEIF ls_bedratetype = 'EXECUTIVE'.
*        lv_charge = ls_bedratetype-rate.
*      ELSEIF ls_bedratetype = 'DOUBLE ROOM'.
*        lv_charge = ls_bedratetype-rate.
*      ELSEIF ls_bedratetype = 'SINGLE ROOM'.
*        lv_charge = ls_bedratetype-rate.
*      ELSEIF ls_bedratetype = 'SUITE'.
*        lv_charge = ls_bedratetype-rate.
*      ELSEIF ls_bedratetype = 'ISOLATED WARD'.
*        lv_charge = ls_bedratetype-rate.
*      ENDIF.
        SELECT SINGLE * FROM zbed_master WHERE
        bedid = @<ls_ipdbed_item>-presentbedid
        AND payer = @lv_payercat
        AND uhid  = @lv_payeruhid
*      AND ratetype = @<ls_ipdbed_item>-chgbl_rate_typ  "changed by sudipta 30.07.25
        AND validfo <= @<ls_ipdbed_item>-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
        AND validto >= @<ls_ipdbed_item>-fromdt
        AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
        INTO @ls_bedratetype.
        IF ls_bedratetype IS INITIAL .
          SELECT SINGLE * FROM zbed_master WHERE
                bedid = @<ls_ipdbed_item>-presentbedid
                AND payer = @lv_payercat
                AND uhid  IS INITIAL
                AND validfo <= @<ls_ipdbed_item>-fromdt              "Changed by Sudipta for rate struc date range on 02.09.25
                AND validto >= @<ls_ipdbed_item>-fromdt
                AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
                INTO @ls_bedratetype.
        ENDIF.
        <ls_ipdbed_item>-charge = ls_bedratetype-rate.
        <ls_ipdbed_item>-noofdays = <ls_ipdbed_item>-todt - <ls_ipdbed_item>-fromdt.
        <ls_ipdbed_item>-rate = <ls_ipdbed_item>-noofdays  *  <ls_ipdbed_item>-charge.
        <ls_ipdbed_item>-cuky_field = 'INR'.
        IF <ls_ipdbed_item>-sl_no = '3301'.
          lv_netamt3301 = <ls_ipdbed_item>-rate.
        ELSE.
          lv_netamt += <ls_ipdbed_item>-rate.
        ENDIF.
      ENDLOOP.
    ENDIF.
    IF lv_netamt IS NOT INITIAL.
      ls_ipd_bed-bednetamount = lv_netamt.
    ELSE.
      ls_ipd_bed-bednetamount = lv_netamt3301.
    ENDIF.

    APPEND ls_ipd_bed TO lt_ipdbed.
    CLEAR: ls_ipd_bed, lv_netamt.
    " Deleting Exsiting Data

    SELECT * FROM zipd_bed
    WHERE patient_id = @lv_patient
    AND adm_id = @lv_admid
    INTO TABLE @DATA(lt_ipdbed_del).

    SELECT * FROM zipd_bed_item
    WHERE patient_id = @lv_patient
    AND adm_id = @lv_admid
    INTO TABLE @DATA(lt_ipdbed_item_del).

    " Old Occupied bed to Available
    IF lv_bedid_new IS NOT INITIAL.
      IF lt_ipdbed_item_del IS NOT INITIAL.
        SELECT * FROM zbed_master_dtld
        FOR ALL ENTRIES IN @lt_ipdbed_item_del
        WHERE bedid = @lt_ipdbed_item_del-presentbedid
        AND location = @lv_loc                               "Patient Location on 15.01.26
        INTO TABLE @DATA(lt_bed_master).
      ENDIF.
      SELECT * FROM zbed_master_dtld
      WHERE bedid = @lv_bedid_old
      AND location = @lv_loc                               "Patient Location on 15.01.26
      APPENDING TABLE @lt_bed_master.
      SELECT * FROM zbed_master_dtld
      WHERE bedid = @lv_bedid_new
      AND location = @lv_loc                               "Patient Location on 15.01.26
      APPENDING TABLE @lt_bed_master.
      DELETE ADJACENT DUPLICATES FROM lt_bed_master COMPARING bedid.
      IF lt_bed_master IS NOT INITIAL.
        LOOP AT lt_bed_master ASSIGNING FIELD-SYMBOL(<ls_bed_master>).
          IF <ls_bed_master>-availability = 'OCCUPIED'.
            <ls_bed_master>-availability = 'AVAILABLE'.
          ENDIF.
          IF <ls_bed_master>-bedid = lv_bedid_new.
            <ls_bed_master>-availability = 'OCCUPIED'.
            LOOP AT lt_ipdbed ASSIGNING FIELD-SYMBOL(<ls_ipdbed>) WHERE bed_id = <ls_bed_master>-bedid.
              <ls_ipdbed>-availability = <ls_bed_master>-availability.
            ENDLOOP.
          ENDIF.

        ENDLOOP.
      ENDIF.
      LOOP AT lt_bed_master INTO DATA(ls_bed_master).
        UPDATE zbed_master_dtld SET availability = @ls_bed_master-availability
        WHERE bedid = @ls_bed_master-bedid
        AND location = @lv_loc.                              "Patient Location on 15.01.26.
      ENDLOOP.
    ENDIF.

    DELETE zipd_bed FROM TABLE @lt_ipdbed_del.
    DELETE zipd_bed_item FROM TABLE @lt_ipdbed_item_del.
    MODIFY zipd_bed FROM TABLE @lt_ipdbed.
    MODIFY zipd_bed_item FROM TABLE @lt_ipdbed_item.

    " For Patient Bill ZPATBH_BED
    DATA: lt_patbh_bed_new TYPE TABLE OF zpatbh_bed,
          ls_patbh_bed_new TYPE zpatbh_bed.
    DATA: lt_pobh_bed_new TYPE TABLE OF zpobh_bed,
          ls_pobh_bed_new TYPE zpobh_bed.
    SELECT * FROM zpatbh_bed
    WHERE ipdbill = @ls_ipd_patbill-ipd_bill
    AND patientid = @lv_patient
    INTO TABLE @DATA(lt_patbh_bed_old).
    DATA lv_item TYPE zitm_no.
    lv_item = 1.
    DATA(lt_ipdbed_item_descend) = lt_ipdbed_item.
    LOOP AT lt_ipdbed_item INTO ls_ipd_bed_item.

      IF lv_bedid_new <> lv_bedid_old. " Bed changed
        CLEAR: ls_patbh_bed_new.
        ls_patbh_bed_new-patientid   = lv_patient.
        ls_patbh_bed_new-ipdbill     = ls_ipd_patbill-ipd_bill.
        ls_patbh_bed_new-admid       = ls_ipd_patbill-adm_id.
        ls_patbh_bed_new-admissiondate = is_admission-adm_date.
        ls_patbh_bed_new-itmno       = lv_item.
        ls_patbh_bed_new-currentdate = is_admission-eff_date.
        ls_patbh_bed_new-noofdays    = lv_date - is_admission-eff_date + 1.
        ls_patbh_bed_new-rate        = ls_ipd_bed_item-charge.
        ls_patbh_bed_new-amount      = ls_ipd_bed_item-charge * ls_patbh_bed_new-noofdays.
        ls_patbh_bed_new-billhead    = 'BED CHARGES'.
        ls_patbh_bed_new-subbillhead = 'BED CHARGES'.
        ls_patbh_bed_new-matnr       = lv_bedid_new.
        ls_patbh_bed_new-matdesc     = lv_bed.

        ls_patbh_bed_new-payercat    = lv_payercat.
        ls_patbh_bed_new-payername   = is_admission-payeruhid.
        ls_patbh_bed_new-payeruhid   = lv_payeruhid.
        ls_patbh_bed_new-cukyfield   = 'INR'.

        APPEND ls_patbh_bed_new TO lt_patbh_bed_new.
        CLEAR: ls_patbh_bed_new.
      ELSE. " Bed not changed need to update rate based on payer
        IF lt_patbh_bed_old IS NOT INITIAL.
*          DATA(row_count) = lines( lt_patbh_bed_old ).
*          IF lt_patbh_bed_old[ 1 ]-matnr = ''.
*          ELSE.
          LOOP AT lt_patbh_bed_old INTO DATA(ls_patbh_bed_old).
            IF ls_ipd_bed_item-presentbedid EQ ls_patbh_bed_old-matnr AND ls_ipd_bed_item-sl_no <> '3301'. "AND ls_ipd_bed_item-todt GE ls_patbh_bed_old-currentdate.
              MOVE-CORRESPONDING ls_patbh_bed_old TO ls_patbh_bed_new.

              ls_patbh_bed_new-admid       = ls_ipd_patbill-adm_id.
              ls_patbh_bed_new-admissiondate = is_admission-adm_date.
              ls_patbh_bed_new-currentdate   = ls_ipd_bed_item-fromdt.
              ls_patbh_bed_new-noofdays    = ls_ipd_bed_item-todt - ls_ipd_bed_item-fromdt.
              ls_patbh_bed_new-rate   = ls_ipd_bed_item-charge.
              ls_patbh_bed_new-itmno   = lv_item.
              ls_patbh_bed_new-amount = ls_ipd_bed_item-charge * ls_patbh_bed_new-noofdays.
              ls_patbh_bed_new-payercat = lv_payercat.
              ls_patbh_bed_new-payername = is_admission-payeruhid.
              ls_patbh_bed_new-payeruhid = lv_payeruhid.
              ls_patbh_bed_new-cukyfield = 'INR'.
              APPEND ls_patbh_bed_new TO lt_patbh_bed_new.
              CLEAR: ls_patbh_bed_new.
            ENDIF.
          ENDLOOP.
*          ENDIF.
        ELSE. " No Bed changed as well as no old bed is there in Patient Bill
          CLEAR: ls_patbh_bed_new.
          ls_patbh_bed_new-patientid   = lv_patient.
          ls_patbh_bed_new-ipdbill     = ls_ipd_patbill-ipd_bill.
          ls_patbh_bed_new-admid       = ls_ipd_patbill-adm_id.
          ls_patbh_bed_new-admissiondate = is_admission-adm_date.
          ls_patbh_bed_new-itmno       = lv_item.
          ls_patbh_bed_new-currentdate = ls_ipd_bed_item-fromdt.
          ls_patbh_bed_new-noofdays    = lv_date - ls_ipd_bed_item-fromdt.
          ls_patbh_bed_new-rate        = ls_ipd_bed_item-charge.
          ls_patbh_bed_new-amount      = ls_ipd_bed_item-charge * ls_patbh_bed_new-noofdays.
          ls_patbh_bed_new-billhead    = 'BED CHARGES'.
          ls_patbh_bed_new-subbillhead = 'BED CHARGES'.
          ls_patbh_bed_new-matnr       = ls_ipd_bed_item-presentbedid.
          ls_patbh_bed_new-matdesc     = ls_ipd_bed_item-presentbed.

          ls_patbh_bed_new-payercat    = lv_payercat.
          ls_patbh_bed_new-payername   = is_admission-payeruhid.
          ls_patbh_bed_new-payeruhid   = lv_payeruhid.
          ls_patbh_bed_new-cukyfield   = 'INR'.

          APPEND ls_patbh_bed_new TO lt_patbh_bed_new.
          CLEAR: ls_patbh_bed_new.
        ENDIF.
      ENDIF.
      lv_item += 1.
    ENDLOOP.
    SORT lt_patbh_bed_new BY currentdate.
    DELETE ADJACENT DUPLICATES FROM lt_patbh_bed_new COMPARING patientid ipdbill admid currentdate matnr.
*    DELETE ADJACENT DUPLICATES FROM lt_patbh_bed_new.

    " For Posting Bill ZPOBH_bed
    SELECT * FROM zpobh_bed
    WHERE ipdbill = @ls_ipd_patbill-ipd_bill
    AND patientid = @lv_patient
    INTO TABLE @DATA(lt_pobh_bed_old).
    IF lt_ipdbed_item_descend IS NOT INITIAL.
      SORT lt_ipdbed_item_descend BY sl_no DESCENDING.
      DELETE lt_ipdbed_item_descend WHERE sl_no = '3301'. "comment on 06-04-2025
      IF lt_ipdbed_item_descend IS NOT INITIAL.
        DATA(ls_last_ipdbed) = lt_ipdbed_item_descend[ 1 ].
      ENDIF.
    ENDIF.
    DATA(lt_patbh_bed_desc_old) = lt_patbh_bed_old.
    DATA(lt_patbh_bed_desc_new) = lt_patbh_bed_new.
*    DATA ls_patbh_bed_new LIKE LINE OF lt_patbh_bed_new.
    IF lt_patbh_bed_desc_old IS NOT INITIAL.
      SORT lt_patbh_bed_desc_old BY currentdate DESCENDING.
      SORT lt_patbh_bed_desc_new BY currentdate DESCENDING.
      DATA(ls_last_patbhbed_old) = lt_patbh_bed_desc_old[ 1 ].
      IF lt_patbh_bed_desc_new IS NOT INITIAL.
        DATA(ls_last_patbhbed_new) = lt_patbh_bed_desc_new[ 1 ].
      ENDIF.
      IF ls_last_ipdbed-fromdt = ls_last_patbhbed_new-currentdate AND ls_last_patbhbed_new-currentdate IS NOT INITIAL.
        MOVE-CORRESPONDING ls_last_patbhbed_new TO ls_patbh_bed_new.
        ls_patbh_bed_new-currentdate = ls_last_patbhbed_old-currentdate + 1 .
        ls_patbh_bed_new-matnr = ls_last_ipdbed-changablebedid.
        ls_patbh_bed_new-matdesc = ls_last_ipdbed-changablebed.
        IF lv_payeruhid IS NOT INITIAL AND ls_last_ipdbed-changablebedid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_last_ipdbed-changablebedid
          AND payer = @lv_payercat
          AND uhid  = @lv_payeruhid
          INTO @ls_bedratetype.
        ENDIF.
        IF (  ls_bedratetype IS INITIAL OR lv_payeruhid IS INITIAL ) AND ls_last_ipdbed-changablebedid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_last_ipdbed-changablebedid
          AND payer = @lv_payercat
          AND uhid  IS INITIAL
          INTO @ls_bedratetype.
        ENDIF.
        ls_patbh_bed_new-noofdays = lv_date - ls_patbh_bed_new-currentdate.
        IF ls_patbh_bed_new-noofdays IS INITIAL.
          ls_patbh_bed_new-noofdays = 1.
        ENDIF.
        ls_patbh_bed_new-rate = ls_bedratetype-rate.
        ls_patbh_bed_new-amount = ls_bedratetype-rate * ls_patbh_bed_new-noofdays.
        ls_patbh_bed_new-cukyfield = 'INR'.
        APPEND ls_patbh_bed_new TO lt_patbh_bed_new.
        CLEAR: ls_patbh_bed_new.
      ELSE. " For first entry in admission
        IF lt_ipdbed_item_descend IS INITIAL AND lv_bedid_new = lv_bedid_old.
          MOVE-CORRESPONDING ls_last_patbhbed_old TO ls_patbh_bed_new.
          ls_patbh_bed_new-currentdate = is_admission-eff_date.
          ls_patbh_bed_new-noofdays = lv_date - is_admission-eff_date + 1.
          IF ls_patbh_bed_new-noofdays IS INITIAL.
            ls_patbh_bed_new-noofdays = 1.
          ENDIF.
          ls_patbh_bed_new-rate = ls_bedratetype-rate.
          ls_patbh_bed_new-amount = ls_bedratetype-rate * ls_patbh_bed_new-noofdays.
          ls_patbh_bed_new-cukyfield = 'INR'.
          APPEND ls_patbh_bed_new TO lt_patbh_bed_new.
          CLEAR: ls_patbh_bed_new.
        ENDIF.
      ENDIF.

    ENDIF.

    lt_pobh_bed_new = CORRESPONDING #( lt_patbh_bed_new ).
    DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_old.
    DELETE zpobh_bed FROM TABLE @lt_pobh_bed_old.
    MODIFY zpatbh_bed FROM TABLE @lt_patbh_bed_new.
    MODIFY zpobh_bed FROM TABLE @lt_pobh_bed_new.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Service
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    CLEAR: lv_charge.
    SELECT * FROM zipd_spr
    WHERE patientid = @lv_patient
    AND adm_id = @lv_admid
    INTO TABLE @DATA(lt_spr).

    IF lt_spr IS NOT INITIAL.
      SELECT * FROM zipd_spr_item
      FOR ALL ENTRIES IN @lt_spr
      WHERE patientid = @lt_spr-patientid
      AND adm_id = @lt_spr-adm_id
      INTO TABLE @DATA(lt_spr_item).
    ENDIF.
    DATA(lt_spr_old) = lt_spr.
    DATA(lt_spr_item_old) = lt_spr_item.
    LOOP AT lt_spr ASSIGNING FIELD-SYMBOL(<ls_spr>).

      LOOP AT lt_spr_item ASSIGNING FIELD-SYMBOL(<ls_spr_item>)
      WHERE patientid = <ls_spr>-patientid
      AND adm_id = <ls_spr>-adm_id
      AND sprno = <ls_spr>-sprno.
        """""""""""""Rate Structure"""""""""""""""

        SELECT MAX( sl_no ) FROM zipd_bed_item
        WHERE adm_id = @<ls_spr_item>-adm_id
        AND patient_id = @<ls_spr_item>-patientid
        AND ( todt GE @<ls_spr>-zdate OR todt LT @<ls_spr>-zdate )
        AND fromdt LE @<ls_spr>-zdate
        AND sl_no <> 3301
        INTO @DATA(max_sl).

        SELECT SINGLE * FROM zipd_bed_item
        WHERE adm_id = @<ls_spr_item>-adm_id
        AND patient_id = @<ls_spr_item>-patientid
         AND ( todt GE @<ls_spr>-zdate OR todt LT @<ls_spr>-zdate )
         AND fromdt LE @<ls_spr>-zdate
        AND sl_no = @max_sl
        INTO @DATA(ls_bed).
        IF ls_bed IS NOT INITIAL. " " Existing beds But changed Payer details

        ENDIF.
        SELECT SINGLE * FROM zpayer_rate_hd
        WHERE payer = @lv_payercat
        AND uhid = @lv_payeruhid " Changed By Rajib 25-01-2025
        INTO @DATA(ls_payhd).
        IF ls_payhd IS INITIAL.
          SELECT SINGLE * FROM zpayer_rate_hd
          WHERE payer = @lv_payercat
          AND uhid IS INITIAL " Changed By Rajib 25-01-2025
          INTO @ls_payhd.
        ENDIF.

        SELECT SINGLE * FROM zpayer_rate_itm
        WHERE payer = @ls_payhd-payer
        AND uhid = @ls_payhd-uhid
        AND matnr = @<ls_spr_item>-matnr
        AND validfo <= @<ls_spr_item>-zdate           "changed for validate date range on 28.08.25
        AND validto >= @<ls_spr_item>-zdate
        AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
        INTO @DATA(ls_spr_item_rate).

        IF ls_spr_item_rate IS INITIAL.
          SELECT SINGLE * FROM zpayer_rate_itm
          WHERE payer = @ls_payhd-payer
          AND uhid IS INITIAL
          AND matnr = @<ls_spr_item>-matnr
          AND validfo <= @<ls_spr_item>-zdate           "changed for validate date range on 28.08.25
          AND validto >= @<ls_spr_item>-zdate
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_spr_item_rate.
        ENDIF.
**************************************************Change for material group ZIMPLANT*****************************************************

        SELECT SINGLE * FROM zpayer_rate_hd
        WHERE payer = @lv_payer_old
        AND uhid = @lv_payeruhid_old
        INTO @DATA(ls_implant_payhd).
        IF ls_implant_payhd IS INITIAL.
          SELECT SINGLE * FROM zpayer_rate_hd
          WHERE payer = @lv_payer_old
          AND uhid IS INITIAL
          INTO @ls_implant_payhd.
        ENDIF.

        SELECT SINGLE * FROM zpayer_rate_itm
        WHERE payer = @ls_implant_payhd-payer
        AND uhid = @ls_implant_payhd-uhid
        AND matnr = @<ls_spr_item>-matnr
        AND validfo <= @<ls_spr_item>-zdate           "changed for validate date range on 28.08.25
        AND validto >= @<ls_spr_item>-zdate
        AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
        INTO @DATA(ls_implant_rate).

        IF ls_implant_rate IS INITIAL.
          SELECT SINGLE * FROM zpayer_rate_itm
          WHERE payer = @ls_implant_payhd-payer
          AND uhid IS INITIAL
          AND matnr = @<ls_spr_item>-matnr
          AND validfo <= @<ls_spr_item>-zdate           "changed for validate date range on 28.08.25
          AND validto >= @<ls_spr_item>-zdate
          AND location = @lv_loc                         "Add location for Siliguri on 22.10.25
          INTO @ls_implant_rate.
        ENDIF.

        DATA: lv_implant_ratetype TYPE zchgbl_rate_typ,
              lv_implant_charge   TYPE zamount.
        IF ls_bed-pre_rate_typ IS NOT INITIAL.
          lv_implant_ratetype = ls_bed-pre_rate_typ.
        ELSE.
          lv_implant_ratetype = ls_admission_old-chgbl_rate_typ.
        ENDIF.

        IF  lv_implant_ratetype = 'ICU'.
          lv_implant_charge = ls_implant_rate-rate2.
        ELSEIF lv_implant_ratetype = 'GENERAL'.
          lv_implant_charge = ls_implant_rate-rate1.
        ELSEIF lv_implant_ratetype = 'GENERAL CRIB'.
          lv_implant_charge = ls_implant_rate-rate1.
        ELSEIF lv_implant_ratetype = 'GENERAL DAY CARE'.
          lv_implant_charge = ls_implant_rate-rate1.
        ELSEIF lv_implant_ratetype = 'DAY CARE'.
          lv_implant_charge = ls_implant_rate-rate3.
        ELSEIF lv_implant_ratetype = 'DOUBLE ROOM'.
          lv_implant_charge = ls_implant_rate-rate4.
        ELSEIF lv_implant_ratetype = 'SINGLE ROOM'.
          lv_implant_charge = ls_implant_rate-rate5.
        ELSEIF lv_implant_ratetype = 'SUITE'.
          lv_implant_charge = ls_implant_rate-rate6.
        ELSEIF lv_implant_ratetype = 'ISOLATED WARD'.
          lv_implant_charge = ls_implant_rate-rate7.
          """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
        ELSEIF lv_implant_ratetype = 'GENERAL ISOLATION'.
          lv_implant_charge = ls_implant_rate-geisorate.
        ELSEIF lv_implant_ratetype = 'PRIVATE ISOLATION'.
          lv_implant_charge = ls_implant_rate-pvtisorate.
        ELSEIF lv_implant_ratetype = 'NURSERY'.
          lv_implant_charge = ls_implant_rate-nursrate.
        ELSEIF lv_implant_ratetype = 'PAEDIATRIC WARD'.
          lv_implant_charge = ls_implant_rate-paedwrdrate.
        ELSEIF lv_implant_ratetype = 'PICU'.
          lv_implant_charge = ls_implant_rate-picurate.
        ELSEIF lv_implant_ratetype = 'NICU'.
          lv_implant_charge = ls_implant_rate-nicurate.
        ELSEIF lv_implant_ratetype = 'ICU LEVEL 1'.
          lv_implant_charge = ls_implant_rate-iculrate.
        ELSEIF lv_implant_ratetype = 'BURN UNIT'.
          lv_implant_charge = ls_implant_rate-burnrate.
        ENDIF.


*********************************************04.02.2025******************************************************
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Service SPR
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

        IF lv_bedid_new IS NOT INITIAL. " Bed is changed
          lv_spr_bedid   = lv_bedid_new.
          lv_spr_bedtype = lv_bed.
        ELSEIF ls_bed-presentbedid IS NOT INITIAL. " Max IPD bed entries
          lv_spr_bedid     = ls_bed-presentbedid.
          lv_spr_bedtype   = ls_bed-presentbed.
        ELSE.
          lv_spr_bedid     = ls_admission_old-alloc_bed.
          lv_spr_bedtype   = ls_admission_old-chgbl_bed_typ.
        ENDIF.

        IF lv_rate_typ_new IS NOT INITIAL.     "changed by sudipta on 30.07.25
          lv_spr_ratetype = lv_rate_typ_new.
        ELSEIF ls_bed-pre_rate_typ IS NOT INITIAL.
          lv_spr_ratetype = ls_bed-pre_rate_typ.
        ELSE.
          lv_spr_ratetype = ls_admission_old-chgbl_rate_typ.
        ENDIF.

        IF lv_payeruhid IS NOT INITIAL.

          IF lv_rate_typ_new IS NOT INITIAL.
            lv_spr_ratetype = lv_rate_typ_new.
          ELSE.
            SELECT SINGLE upper( ratetype ) FROM zbed_master    "comment by sudipta
            WHERE bedid = @lv_spr_bedid
            AND payer = @lv_payercat
            AND uhid = @lv_payeruhid
            INTO @lv_spr_ratetype.
*          ELSE.
            IF lv_spr_ratetype IS INITIAL.
              SELECT SINGLE upper( ratetype )  FROM zbed_master
                WHERE bedid = @lv_spr_bedid
                AND payer = @lv_payercat
                AND uhid IS INITIAL
                INTO @lv_spr_ratetype.
            ENDIF.

          ENDIF.

        ENDIF.
        IF lv_spr_ratetype IS  INITIAL.
          " Existing Beds & Existing payers

          IF ls_admission_old-chgbl_rate_typ IS NOT INITIAL.
            lv_spr_ratetype = ls_admission_old-chgbl_rate_typ.
          ELSE.
            IF lv_payeruhid IS NOT INITIAL.                        "comment by sudipta
              SELECT SINGLE upper( ratetype ) FROM zbed_master
              WHERE bedid = @ls_admission_old-alloc_bed
              AND payer = @lv_payercat
              AND uhid  = @lv_payeruhid
              INTO @lv_spr_ratetype.
            ENDIF.
            IF lv_spr_ratetype IS INITIAL. "OR ls_bedratetype IS INITIAL.
              SELECT SINGLE upper( ratetype ) FROM zbed_master
              WHERE bedid = @ls_admission_old-alloc_bed
              AND payer = @lv_payercat
              AND uhid  IS INITIAL
              INTO @lv_spr_ratetype.
            ENDIF.

          ENDIF.
        ENDIF.
        IF  lv_spr_ratetype = 'ICU'.
          lv_charge = ls_spr_item_rate-rate2.
        ELSEIF lv_spr_ratetype = 'GENERAL'.
          lv_charge = ls_spr_item_rate-rate1.
        ELSEIF lv_spr_ratetype = 'GENERAL CRIB'.
          lv_charge = ls_spr_item_rate-rate1.
        ELSEIF lv_spr_ratetype = 'GENERAL DAY CARE'.
          lv_charge = ls_spr_item_rate-rate1.
        ELSEIF lv_spr_ratetype = 'DAY CARE'.
          lv_charge = ls_spr_item_rate-rate3.
        ELSEIF lv_spr_ratetype = 'DOUBLE ROOM'.
          lv_charge = ls_spr_item_rate-rate4.
        ELSEIF lv_spr_ratetype = 'SINGLE ROOM'.
          lv_charge = ls_spr_item_rate-rate5.
        ELSEIF lv_spr_ratetype = 'SUITE'.
          lv_charge = ls_spr_item_rate-rate6.
        ELSEIF lv_spr_ratetype = 'ISOLATED WARD'.
          lv_charge = ls_spr_item_rate-rate7.
          """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
        ELSEIF lv_spr_ratetype = 'GENERAL ISOLATION'.
          lv_charge = ls_spr_item_rate-geisorate.
        ELSEIF lv_spr_ratetype = 'PRIVATE ISOLATION'.
          lv_charge = ls_spr_item_rate-pvtisorate.
        ELSEIF lv_spr_ratetype = 'NURSERY'.
          lv_charge = ls_spr_item_rate-nursrate.
        ELSEIF lv_spr_ratetype = 'PAEDIATRIC WARD'.
          lv_charge = ls_spr_item_rate-paedwrdrate.
        ELSEIF lv_spr_ratetype = 'PICU'.
          lv_charge = ls_spr_item_rate-picurate.
        ELSEIF lv_spr_ratetype = 'NICU'.
          lv_charge = ls_spr_item_rate-nicurate.
        ELSEIF lv_spr_ratetype = 'ICU LEVEL 1'.
          lv_charge = ls_spr_item_rate-iculrate.
        ELSEIF lv_spr_ratetype = 'BURN UNIT'.
          lv_charge = ls_spr_item_rate-burnrate.
        ENDIF.

**********************************************Change for material group ZIMPLANT*****************************************************
        IF <ls_spr_item>-matgrp = 'ZIMPLANT' AND <ls_spr_item>-charge <> lv_implant_charge.
          lv_charge = <ls_spr_item>-charge.
        ENDIF.
**********************************************Changes for COST OF Material*********************************************************
        SELECT SINGLE * FROM zipd_cost_imp_mt WHERE matnr =  @<ls_spr_item>-matnr AND location = @lv_loc INTO @DATA(ls_cost_of).
        IF ls_cost_of IS NOT INITIAL.
          lv_charge = <ls_spr_item>-charge.
          CLEAR : ls_cost_of.
        ENDIF.
*************************************************************************************************************************************

        <ls_spr_item>-bedno  = lv_spr_bedid.
        <ls_spr_item>-bedtyp = lv_spr_bedtype.
        <ls_spr_item>-charge = lv_charge.
        <ls_spr_item>-payer  = lv_payercat.
        <ls_spr_item>-payeruhid = lv_payeruhid.
        <ls_spr_item>-payerdes = ls_payhd-name.
        <ls_spr_item>-charge = lv_charge.
        <ls_spr_item>-matgrp = <ls_spr_item>-matgrp.
        <ls_spr_item>-matnr = <ls_spr_item>-matnr.
        <ls_spr_item>-quan_field = 'EA'.
        <ls_spr_item>-amt = lv_charge * <ls_spr_item>-zqty.
        CLEAR: ls_spr_item_rate.
      ENDLOOP.
      <ls_spr>-payer = is_admission-payer.
      <ls_spr>-payeruhid = is_admission-payerid.
      <ls_spr>-payerdes = is_admission-payeruhid.

    ENDLOOP.
    IF lt_spr_item IS NOT INITIAL.
      SORT lt_spr_item BY zdate DESCENDING patientid adm_id sprno .
      DELETE zipd_spr_item FROM TABLE @lt_spr_item_old.
      MODIFY: zipd_spr_item FROM TABLE @lt_spr_item.

      IF lt_spr IS NOT INITIAL.
        SORT lt_spr BY zdate DESCENDING patientid adm_id sprno  ASCENDING.
        DELETE zipd_spr FROM TABLE @lt_spr_old.
        MODIFY: zipd_spr FROM TABLE @lt_spr.
      ENDIF.

      " For Patient Bill ZPATBH_BED
      DATA: lt_patbh_spr_new TYPE TABLE OF zpatbh_spr,
            ls_patbh_spr_new TYPE zpatbh_spr.
      DATA: lt_pobh_spr_new TYPE TABLE OF zpobh_spr,
            ls_pobh_spr_new TYPE zpobh_spr.
      SELECT * FROM zpatbh_spr
      WHERE ipdbill = @ls_ipd_patbill-ipd_bill
      AND patientid = @lv_patient
      INTO TABLE @DATA(lt_patbh_spr_old).
      """""""""' Issue Area to solve 13-03-2025 """""""""""""""""""""""""
      LOOP AT lt_spr_item INTO DATA(ls_spr_item).
*        SELECT SINGLE adm_id FROM zipd_fbill_hdr
*        WHERE patient_id = @ls_patbh_spr_old-patientid
*        AND ipd_bill = @ls_patbh_spr_old-ipdbill INTO @DATA(lv_admtemp).
        LOOP AT lt_patbh_spr_old INTO DATA(ls_patbh_spr_old)
            WHERE patientid = ls_spr_item-patientid
            AND currentdate = ls_spr_item-zdate
            AND matnr =  ls_spr_item-matnr.
*          IF ls_spr_item-zdate = ls_patbh_spr_old-currentdate."
          MOVE-CORRESPONDING ls_patbh_spr_old TO ls_patbh_spr_new.
          ls_patbh_spr_new-rate = ls_spr_item-charge.
*          ls_patbh_spr_new- = ls_spr_item-charge.
          ls_patbh_spr_new-payercat = lv_payercat.
          ls_patbh_spr_new-payername = is_admission-payeruhid.
          ls_patbh_spr_new-payeruhid = lv_payeruhid.
          ls_patbh_spr_new-cukyfield = 'INR'.
          APPEND ls_patbh_spr_new TO lt_patbh_spr_new.
          CLEAR: ls_patbh_spr_new.
*          ENDIF.
        ENDLOOP.
      ENDLOOP.
      " For Posting Bill ZPOBH_spr
      SELECT * FROM zpobh_spr
      WHERE ipdbill = @ls_ipd_patbill-ipd_bill
      AND patientid = @lv_patient
      INTO TABLE @DATA(lt_pobh_spr_old).
*      DELETE lt_patbh_spr_new WHERE matnr IS INITIAL.
      DELETE ADJACENT DUPLICATES FROM lt_patbh_spr_new COMPARING patientid ipdbill admid currentdate matnr.
      lt_pobh_spr_new = CORRESPONDING #( lt_patbh_spr_new ).
      DELETE zpatbh_spr FROM TABLE @lt_patbh_spr_old.
      DELETE zpobh_spr FROM TABLE @lt_pobh_spr_old.
      MODIFY zpatbh_spr FROM TABLE @lt_patbh_spr_new.
      MODIFY zpobh_spr FROM TABLE @lt_pobh_spr_new.
    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Correcting Billheads
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA: lt_patbillhead_new TYPE TABLE OF zbill_head_item,
          ls_patbillhead_new TYPE zbill_head_item.
    DATA: lt_tempbillhead_new TYPE TABLE OF zbill_head_item,
          ls_tempbillhead_new TYPE zbill_head_item.
    DATA: lt_pobillhead_new TYPE TABLE OF zipd_pobill_head,
          ls_pobillhead_new TYPE zipd_pobill_head.
    SELECT * FROM zbill_head_item
    WHERE ipd_bill = @ls_ipd_patbill-ipd_bill
    INTO TABLE @DATA(lt_patbillhead_old).
    SELECT * FROM zpatbh_exclude
    WHERE ipdbill = @ls_ipd_patbill-ipd_bill
    INTO TABLE @DATA(lt_patexclude_old).
    CLEAR: ls_patbh_bed_new.
    lt_patbillhead_new = lt_patbillhead_old.
    LOOP AT lt_patbh_spr_new INTO ls_patbh_spr_new.
      SELECT SINGLE * FROM zfinalbillhead
      WHERE mtart = @ls_patbh_spr_new-matgrp
      INTO @DATA(ls_finalbillhead).
      ls_tempbillhead_new-ipd_bill     = ls_ipd_patbill-ipd_bill.
      ls_tempbillhead_new-patient_id   = ls_ipd_patbill-patient_id.
      ls_tempbillhead_new-bill_head    = ls_finalbillhead-billhead.
      ls_tempbillhead_new-bill_subhead = ls_finalbillhead-subbillhead.
      ls_tempbillhead_new-amount       = ls_patbh_spr_new-rate.
      ls_tempbillhead_new-net_amount   = ls_patbh_spr_new-rate.
      ls_tempbillhead_new-cuky         = 'INR'.
      COLLECT ls_tempbillhead_new INTO lt_tempbillhead_new.
      CLEAR: ls_tempbillhead_new.
    ENDLOOP.
    LOOP AT lt_patbh_bed_new INTO ls_patbh_bed_new.

      ls_tempbillhead_new-ipd_bill     = ls_ipd_patbill-ipd_bill.
      ls_tempbillhead_new-patient_id   = ls_ipd_patbill-patient_id.
      ls_tempbillhead_new-bill_head    = 'BED CHARGES'.
      ls_tempbillhead_new-bill_subhead = 'BED CHARGES'.
      ls_tempbillhead_new-amount       = ls_patbh_bed_new-amount.
      ls_tempbillhead_new-net_amount   = ls_patbh_bed_new-amount.
      ls_tempbillhead_new-cuky         = 'INR'.
      COLLECT ls_tempbillhead_new INTO lt_tempbillhead_new.
      CLEAR: ls_tempbillhead_new.
    ENDLOOP.
    LOOP AT lt_patbh_doc_new INTO ls_patbh_doc_new.

      ls_tempbillhead_new-ipd_bill     = ls_ipd_patbill-ipd_bill.
      ls_tempbillhead_new-patient_id   = ls_ipd_patbill-patient_id.
      ls_tempbillhead_new-bill_head    = 'DOCTOR FEES'.
      ls_tempbillhead_new-bill_subhead = 'DOCTOR FEES'.
      ls_tempbillhead_new-amount       = ls_patbh_doc_new-rate.
      ls_tempbillhead_new-net_amount   = ls_patbh_doc_new-rate.
      ls_tempbillhead_new-cuky         = 'INR'.
      COLLECT ls_tempbillhead_new INTO lt_tempbillhead_new.
      CLEAR: ls_tempbillhead_new.
    ENDLOOP.
    LOOP AT lt_tempbillhead_new INTO ls_tempbillhead_new.
      LOOP AT lt_patbillhead_new ASSIGNING FIELD-SYMBOL(<ls_patbillhead_new>).
        IF ls_tempbillhead_new-bill_subhead = <ls_patbillhead_new>-bill_subhead.
          ls_tempbillhead_new-itm_no = <ls_patbillhead_new>-itm_no.
          <ls_patbillhead_new> = CORRESPONDING #( ls_tempbillhead_new ).
        ENDIF.
      ENDLOOP.
    ENDLOOP.
*      LOOP AT lt_patbillhead_new INTO ls_patbillhead_new.
*
*      ENDLOOP.
    SELECT * FROM zipd_pobill_head
    WHERE ipd_bill = @ls_ipd_pobill-ipd_bill
    INTO TABLE @DATA(lt_pobillhead_old).
    SELECT * FROM zpobh_exclude
    WHERE ipdbill = @ls_ipd_pobill-ipd_bill
    INTO TABLE @DATA(lt_poexclude_old).
    lt_pobillhead_new = CORRESPONDING #( lt_patbillhead_new ).
    DELETE zbill_head_item FROM TABLE @lt_patbillhead_old.
    DELETE zipd_pobill_head FROM TABLE @lt_pobillhead_old.
    SORT: lt_patbillhead_new BY ipd_pack AS TEXT DESCENDING." itm_no ASCENDING.
    SORT: lt_pobillhead_new BY  ipd_pack AS TEXT DESCENDING." itm_no ASCENDING.
    MODIFY zbill_head_item FROM TABLE @lt_patbillhead_new.
    MODIFY zipd_pobill_head FROM TABLE @lt_pobillhead_new.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "for exclude part
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA: lt_patexclude_new TYPE TABLE OF zpatbh_exclude.
    DATA: ls_patexclude_new TYPE  zpatbh_exclude.
    DATA: lt_poexclude_new TYPE TABLE OF zpobh_exclude.
    IF lt_patexclude_old IS NOT INITIAL.
      " lt_spr_item
      " lt_ipdbed_item
      " lt_ipd_doc_item
      LOOP AT lt_patexclude_old INTO DATA(ls_patexclude_old).
        " BED
        LOOP AT lt_ipdbed_item INTO ls_ipd_bed_item.
          IF ls_ipd_bed_item-presentbedid = ls_patexclude_old-matnr.
            MOVE-CORRESPONDING ls_patexclude_old TO ls_patexclude_new.
            ls_patexclude_new-rate      = ls_patexclude_old-rate.
            ls_patexclude_new-amount    = ls_patexclude_old-amount.
            ls_patexclude_new-payercat  = lv_payercat.
            ls_patexclude_new-payername = is_admission-payeruhid.
            ls_patexclude_new-payeruhid = lv_payeruhid.
            APPEND ls_patexclude_new TO lt_patexclude_new.
            CLEAR: ls_patexclude_new.
          ENDIF.
        ENDLOOP.
        " SPR
        LOOP AT lt_spr_item INTO ls_spr_item.
          IF ls_spr_item-matnr = ls_patexclude_old-matnr.
            MOVE-CORRESPONDING ls_patexclude_old TO ls_patexclude_new.
            ls_patexclude_new-rate      = ls_patexclude_old-rate.
            ls_patexclude_new-amount    = ls_patexclude_old-amount.
            ls_patexclude_new-payercat  = lv_payercat.
            ls_patexclude_new-payername = is_admission-payeruhid.
            ls_patexclude_new-payeruhid = lv_payeruhid.
            APPEND ls_patexclude_new TO lt_patexclude_new.
            CLEAR: ls_patexclude_new.
          ENDIF.
        ENDLOOP.
        " Doctor
        LOOP AT lt_ipd_doc_item INTO ls_ipd_doc_item.
          IF ls_ipd_doc_item-doc_visit_id = ls_patexclude_old-matnr.
            MOVE-CORRESPONDING ls_patexclude_old TO ls_patexclude_new.
            ls_patexclude_new-rate      = ls_patexclude_old-rate.
            ls_patexclude_new-amount    = ls_patexclude_old-amount.
            ls_patexclude_new-payercat  = lv_payercat.
            ls_patexclude_new-payername = is_admission-payeruhid.
            ls_patexclude_new-payeruhid = lv_payeruhid.
            APPEND ls_patexclude_new TO lt_patexclude_new.
            CLEAR: ls_patexclude_new.
          ENDIF.
        ENDLOOP.
      ENDLOOP.
    ENDIF.
    DELETE ADJACENT DUPLICATES FROM lt_patexclude_new.
    lt_poexclude_new = CORRESPONDING #( lt_patexclude_new ).
    SORT lt_poexclude_new BY currentdate DESCENDING patientid admid itmno ASCENDING.
    SORT lt_patexclude_new BY currentdate DESCENDING patientid admid itmno ASCENDING.
    DELETE zpatbh_exclude FROM TABLE @lt_patexclude_old.
    DELETE zpobh_exclude FROM TABLE @lt_poexclude_old.
    MODIFY zpobh_exclude FROM TABLE @lt_poexclude_new.
    MODIFY zpatbh_exclude FROM TABLE @lt_patexclude_new.


  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(lv_admid)     = 'IPA4000382'.
    DATA(lv_patientid) = '1000300128'.
    DATA(lv_payeruhid) = '10010'.
    DATA(lv_payercat)  = 'ZCGH'.
    DATA(lv_bedid_new)     = '5004'.

    SELECT SINGLE * FROM zipd_adm
    WHERE patient_id = @lv_patientid
    AND adm_id = @lv_admid
    INTO @DATA(ls_admission_new).

    ls_admission_new-payer = lv_payercat.

    ls_admission_new-payerid = lv_payeruhid.

    ls_admission_new-alloc_bed = lv_bedid_new.

    CALL METHOD adjustpayer_rate( is_admission = ls_admission_new ).
    out->write( 'Done Changing' ).

  ENDMETHOD.
ENDCLASS.
