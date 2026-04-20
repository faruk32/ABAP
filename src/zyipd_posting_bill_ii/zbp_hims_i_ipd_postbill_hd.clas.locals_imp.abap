CLASS lhc_zhims_i_ipd_postbill_sp_1 DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS payerclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_spr_hd~payerclassify.

    METHODS setsystemtime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_spr_hd~setsystemtime.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_sp_1 IMPLEMENTATION.

  METHOD payerclassify.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
     ENTITY zhims_i_ipd_postbill_spr_hd ALL FIELDS WITH
     CORRESPONDING #( keys )
     RESULT DATA(lt_spr).

    LOOP AT lt_spr INTO DATA(ls_spr).
      SELECT SINGLE * FROM zipd_adm
      WHERE
       adm_id = @ls_spr-adm_id
      INTO @DATA(lt_adm).

      MODIFY ENTITY IN LOCAL MODE
      zhims_i_ipd_postbill_spr_hd

     UPDATE
     FIELDS ( payer payeruhid payerdes name ) WITH
       VALUE #( (
                  %key = ls_spr-%key
                  %is_draft = ls_spr-%is_draft
                     payer = lt_adm-payer
                     payeruhid = lt_adm-payerid
                     payerdes = lt_adm-payeruhid
                     name = lt_adm-full_name
                  %control = VALUE #(

                     payer     = if_abap_behv=>mk-on
                     payeruhid = if_abap_behv=>mk-on
                     payerdes  = if_abap_behv=>mk-on
                     name     = if_abap_behv=>mk-on
                    ) ) ).


    ENDLOOP.
  ENDMETHOD.

  METHOD setsystemtime.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_postbill_hd,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_postbill_hd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_postbill_hd.
*    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(lv_date).

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_spr_hd  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(it_hdr)
     FAILED DATA(it_hdr_failed)..

    DATA: lv_sprdate TYPE zhims_i_zipd_spr-zdate.

    LOOP AT it_hdr INTO DATA(wa_hdr).
      SELECT * FROM zipd_adm
      WHERE patient_id = @wa_hdr-patientid
      AND adm_id = @wa_hdr-adm_id
      INTO TABLE @DATA(it_adm).

      SELECT * FROM zipd_discharge
      WHERE zpatientid  = @wa_hdr-patientid
      AND zadmissionid = @wa_hdr-adm_id
      INTO TABLE @DATA(it_dis).

      LOOP AT it_adm INTO DATA(ls_adm).
        IF wa_hdr-zdate GE ls_adm-adm_date.
          lv_sprdate = wa_hdr-zdate.
          LOOP AT it_dis INTO DATA(ls_dis).
            IF lv_sprdate LT ls_dis-zdate.
              lv_sprdate = wa_hdr-zdate.
            ELSE.
              lv_sprdate = 0.
            ENDIF.
          ENDLOOP.
        ELSE.
          lv_sprdate = 0.
        ENDIF.

        MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_postbill_spr_hd
        UPDATE FIELDS ( zdate ztime zsystdate zsysttime )
        WITH VALUE #(
                      ( %key = wa_hdr-%key
                        %is_draft = wa_hdr-%is_draft

                        ztime = valid_time
                        zsystdate = lv_date
                        zsysttime = valid_time
                        %control = VALUE #(
                       ztime        = if_abap_behv=>mk-on
                       zsystdate    = if_abap_behv=>mk-on
                       zsysttime    = if_abap_behv=>mk-on
                      ) ) )
         MAPPED mapped_resp
         FAILED failed_resp
         REPORTED  reported_resp.

      ENDLOOP.
    ENDLOOP.
    CLEAR: it_hdr.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_doc DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS flags FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_doc~flags.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_doc~calculatenetamt.

    METHODS docfeesclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_doc~docfeesclassify.

    METHODS sys_fields_item FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_doc~sys_fields_item.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_doc IMPLEMENTATION.

  METHOD flags.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
          ENTITY zhims_i_ipd_postbill_doc ALL FIELDS WITH
          CORRESPONDING #( keys )
          RESULT DATA(lt_doc_item).

    LOOP AT lt_doc_item INTO DATA(ls_item).

      ls_item-zadd = 'W'.
*      ls_item-display = abap_true.


      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_doc
         UPDATE FIELDS ( zadd display )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
                         zadd = ls_item-zadd
*                         display = ls_item-display
                     %control = VALUE #(
                    zadd    = if_abap_behv=>mk-on
*                    display = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.

  ENDMETHOD.

  METHOD calculatenetamt.
  ENDMETHOD.

  METHOD docfeesclassify.
*    DATA(obj_fees) = NEW zcl_billhead_api_handler(  ).

    DATA: lv_charge   TYPE zhims_i_ipd_doc_visit_itm-charge,
          lv_cuky     TYPE zhims_i_ipd_doc_visit_itm-cuky,
          lv_bed      TYPE zalloc_bed,
          lv_bedty    TYPE zchgbl_bed_typ,
          lv_ratetype TYPE zi_payer_bed_item-ratetype.
    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).

    DATA: lv_stime TYPE timezone,
          lv_etime TYPE zhims_i_ipd_doc_visit_itm-vtime.

*    GET TIME STAMP FIELD DATA(systime).
*    CONVERT TIME STAMP systime TIME ZONE stime INTO TIME DATA(lv_stime).
*    CONVERT TIME STAMP systime TIME ZONE etime INTO TIME DATA(lv_etime).

    lv_stime = '220000'.
    lv_etime = '060000'.

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY  zhims_i_ipd_postbill_doc
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_item)
    ENTITY zhims_i_ipd_postbill_hd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_header).

    LOOP AT it_header INTO DATA(wa_header).
      LOOP AT it_item INTO DATA(wa_item).

*        SELECT * FROM zdoc_payer_rate
*        WHERE payer = @wa_header-payer
*        AND docid = @wa_item-doc_visit_id
*        INTO TABLE @DATA(it_doctor).
*
*        LOOP AT it_doctor INTO DATA(wa_mat).
*
*          IF wa_item-vtime GE lv_stime OR wa_item-vtime LE lv_etime.
*            wa_item-charge = wa_mat-rate * 2.
*            wa_item-cuky = wa_mat-cuky_field.
*          ELSE.
*            wa_item-charge = wa_mat-rate.
*            wa_item-cuky = wa_mat-cuky_field.
*          ENDIF.
*        ENDLOOP.

*****************************************change by Sudipta**********************************************************

        SELECT SINGLE * FROM zipd_bed
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
        INTO @DATA(ls_bhdr).

*      SELECT MAX( sl_no ) FROM zipd_bed_item
*      WHERE adm_id = @wa_item-adm_id
*      AND patient_id = @wa_item-patient_id
**        AND todt GE @wa_header-vdate
*      AND todt GE @wa_item-vdate
*      AND todt LE @lv_date
*      INTO @DATA(max_sl).

        SELECT MAX( sl_no ) FROM zipd_bed_item   " changed on 09.04.25
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
*        AND todt GE @wa_header-vdate
        AND fromdt LE @wa_item-sdate
        AND ( todt GE @wa_item-sdate OR todt LT @wa_item-sdate )
        INTO @DATA(max_sl).

        SELECT SINGLE * FROM zipd_bed_item
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
*        AND todt GE @wa_header-vdate
*      AND todt GE @wa_item-vdate
*      AND todt LE @lv_date
        AND sl_no = @max_sl
        INTO @DATA(ls_bed).

        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
        INTO @DATA(ls_payer). " payer fetching from Admission there Payer Uhid =  Payer Name, Payer id  = Payer Uhid

        SELECT SINGLE * FROM zpayer_rate_hd
         WHERE payer = @ls_payer-payer
         AND uhid = @ls_payer-payerid
*        AND name = @ls_payer-payeruhid
         INTO @DATA(ls_payhd).

        SELECT SINGLE * FROM zdoc_payer_rate
        WHERE payer = @ls_payhd-payer
        AND uhid = @ls_payhd-uhid
        AND docid = @wa_item-doc_visit_id
        INTO @DATA(ls_doc_rate).

*****************************************************************************

*      SELECT SINGLE * FROM zbed_master
*       WHERE payer = @ls_payhd-payer
*       AND uhid = @ls_payhd-uhid
*       AND bedid = @ls_bed-changablebedid
*       INTO @DATA(ls_ratetype).

        IF ls_doc_rate IS INITIAL.
          SELECT SINGLE * FROM zdoc_payer_rate
          WHERE payer = @ls_payer-payer
          AND uhid IS INITIAL
          AND docid = @wa_item-doc_visit_id
          INTO @ls_doc_rate.
        ENDIF.

**********************************************************************************

*     IF ls_bed-changablebedid IS NOT INITIAL.
*        lv_bed = ls_bed-changablebedid.
*        lv_bedty = ls_bed-changablebed.
*        IF  ls_bed-todt LE wa_item-sdate .
*          OR ls_bed-todt LT wa_item-sdate .
        IF ls_bed-changablebedid IS NOT INITIAL AND ls_bed-presentbedid IS NOT INITIAL. " change bed type on 07-04-25
          lv_bed = ls_bed-changablebedid.
          lv_bedty = ls_bed-changablebed.
          IF ls_bed-chgbl_rate_typ IS NOT INITIAL.
            lv_ratetype = ls_bed-chgbl_rate_typ.  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
            WHERE payer = @ls_payhd-payer
            AND uhid = @ls_payhd-uhid
            AND bedid = @ls_bed-changablebedid
            INTO @DATA(ls_ratetype).

            IF ls_ratetype IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_bed-changablebedid
              INTO @ls_ratetype.
            ENDIF.

            lv_ratetype = to_upper( ls_ratetype-ratetype ).
            lv_ratetype = to_upper( ls_ratetype-ratetype ).

          ENDIF.
          IF  lv_ratetype = 'ICU'.
            lv_charge = ls_doc_rate-icurate.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'EXECUTIVE'.
            lv_charge = ls_doc_rate-exerate.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_doc_rate-dourate.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_doc_rate-sinrate.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_doc_rate-suirate.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_doc_rate-isorate.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_doc_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_doc_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_doc_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_doc_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_doc_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_doc_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_doc_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_doc_rate-burnrate.
          ENDIF.


        ELSEIF ls_bed-changablebedid IS INITIAL AND ls_bed-presentbedid IS NOT INITIAL.
          lv_bed = ls_bed-presentbedid.
          lv_bedty = ls_bed-presentbed.
          IF ls_bed-pre_rate_typ IS NOT INITIAL.
            lv_ratetype = ls_bed-pre_rate_typ.  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payhd-payer
              AND uhid = @ls_payhd-uhid
              AND bedid = @ls_bed-presentbedid
              INTO @DATA(ls_ratetype2).

            IF ls_ratetype2 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_bed-presentbedid
              INTO @ls_ratetype2.
            ENDIF.

            lv_ratetype = to_upper( ls_ratetype2-ratetype ).

          ENDIF.

          IF  lv_ratetype = 'ICU'.
            lv_charge = ls_doc_rate-icurate.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'EXECUTIVE'.
            lv_charge = ls_doc_rate-exerate.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_doc_rate-dourate.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_doc_rate-sinrate.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_doc_rate-suirate.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_doc_rate-isorate.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_doc_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_doc_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_doc_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_doc_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_doc_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_doc_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_doc_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_doc_rate-burnrate.

          ENDIF.

*        ELSEIF ls_payer-chgbl_bed_typ IS NOT INITIAL.
***************************************************************************************************
        ELSEIF ls_bed-changablebedid IS INITIAL AND ls_bed-presentbedid IS NOT INITIAL.
          lv_bed = ls_bhdr-bed_id.
          lv_bedty = ls_bhdr-bed_type.
          IF ls_payer-chgbl_rate_typ IS NOT INITIAL.
            lv_ratetype = ls_payer-chgbl_rate_typ.  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payhd-payer
              AND uhid = @ls_payhd-uhid
              AND bedid = @ls_payer-alloc_bed
              INTO @DATA(ls_ratetype3).

            IF ls_ratetype3 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_payer-alloc_bed
              INTO @ls_ratetype3.
            ENDIF.

            lv_ratetype = to_upper( ls_ratetype3-ratetype ).
**********************************************************************************************************8888
          ENDIF.


          IF  lv_ratetype = 'ICU'.
            lv_charge = ls_doc_rate-icurate.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'EXECUTIVE'.
            lv_charge = ls_doc_rate-exerate.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_doc_rate-dourate.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_doc_rate-sinrate.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_doc_rate-suirate.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_doc_rate-isorate.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_doc_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_doc_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_doc_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_doc_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_doc_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_doc_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_doc_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_doc_rate-burnrate.
          ENDIF.

        ENDIF.
*        ENDIF.
        SELECT SINGLE payer FROM zipd_adm WHERE adm_id = @wa_item-adm_id INTO @DATA(lv_payer).
        IF lv_payer = 'ZTPC'         "Changed on 29.04.25
        OR lv_payer = 'ZTPA'
        OR lv_payer = 'ZPPN'
        OR lv_payer = 'ZIND'
        OR lv_payer = 'ZINS'.
          IF wa_item-vtime GE lv_stime OR wa_item-vtime LE lv_etime.
            wa_item-charge = lv_charge * 2.
            wa_item-cuky = 'INR'.
          ELSE.
            wa_item-charge = lv_charge.
            wa_item-cuky = 'INR'.
          ENDIF.
        ELSE.
          wa_item-charge = lv_charge.
          wa_item-cuky = 'INR'.
        ENDIF.

********************************************************************************************************************

        MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_postbill_doc
        UPDATE FIELDS ( charge cuky )
        WITH VALUE #( (         %key = wa_item-%key
                                %is_draft = wa_item-%is_draft

                                charge = wa_item-charge
                                cuky = 'INR'
                            %control = VALUE #(
                                charge    = if_abap_behv=>mk-on
                                cuky = if_abap_behv=>mk-on

                          ) ) ) .

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD sys_fields_item.


    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    DATA(lv_app) = 'NO'.


    READ ENTITY  IN LOCAL MODE zhims_i_ipd_postbill_doc
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(doc_visit)
    FAILED DATA(doc_visit_read_failed).


    MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_doc
    UPDATE FIELDS ( vtime appvd ) WITH
    VALUE #( FOR visit IN doc_visit (

                   %key = visit-%key
                   %is_draft = visit-%is_draft
                   doc_visit_id = visit-doc_visit_id
*                   sdate = sys_date
                   vtime = systime_local
                   appvd = lv_app
                %control = VALUE #(

*                   sdate    = if_abap_behv=>mk-on
                   vtime    = if_abap_behv=>mk-on
                   appvd    = if_abap_behv=>mk-on
                  ) ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_zhims_i_ipd_postbill_hd DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_postbill_hd IMPLEMENTATION.

  METHOD save_modified.

    DATA : lt_phar_item_del  TYPE STANDARD TABLE OF zphr_drug_itm,
           ls_phar_item_del  TYPE STANDARD TABLE OF zphr_drug_itm,
           lt_phar_rfnd_del  TYPE STANDARD TABLE OF zphrfnd_partial,
           lt_phar_rfnd1_del TYPE STANDARD TABLE OF zphar_rfnd_item.
    DATA : lt_spr_item_del TYPE STANDARD TABLE OF zipd_spr_item,
           ls_spr_item_del TYPE STANDARD TABLE OF zipd_spr_item.

    DATA: lv_identifier TYPE char03.
    DATA: ls_item_del TYPE zpost_del_item,
          lt_item_del TYPE STANDARD TABLE OF zpost_del_item.
    DATA : report_success LIKE LINE OF reported-zhims_i_ipd_postbill_hd.
    IF create-zhims_i_ipd_postbill_del_item IS NOT INITIAL.
      LOOP AT create-zhims_i_ipd_postbill_del_item INTO DATA(ls_del).
        ls_item_del-patient_id  = ls_del-patient_id.
        ls_item_del-adm_id      = ls_del-adm_id     .
        ls_item_del-itemno      = ls_del-itemno .
        ls_item_del-bill_type   = ls_del-bill_type  .
        ls_item_del-mat_des     = ls_del-mat_des    .
        ls_item_del-matnr       =  ls_del-matnr     .
        APPEND ls_item_del TO lt_item_del.
        CLEAR: ls_item_del.
      ENDLOOP.
      LOOP AT lt_item_del INTO ls_item_del.
        IF ls_item_del-bill_type = 'PHAR'.
          SELECT * FROM zphr_drug_itm WHERE zpatient_id = @ls_item_del-patient_id
          AND stlocation = 'KLIP'
          AND adm_id = @ls_item_del-adm_id
          AND drug_batch = @ls_item_del-matnr
          INTO TABLE @ls_phar_item_del.
          APPEND LINES OF ls_phar_item_del TO lt_phar_item_del.
          CLEAR : ls_phar_item_del.

          SELECT * FROM zphrfnd_partial WHERE zpatientid = @ls_item_del-adm_id
*          AND stlocation = 'KLIP'
*          AND adm_id = @ls_item_del-adm_id
          AND drugdes = @ls_item_del-matnr
          INTO TABLE @DATA(ls_phar_rfnd_del).
          APPEND LINES OF ls_phar_rfnd_del TO lt_phar_rfnd_del.
          CLEAR : ls_phar_rfnd_del.

          SELECT * FROM zphar_rfnd_item WHERE zpatient_id = @ls_item_del-adm_id
*          AND stlocation = 'KLIP'
*          AND adm_id = @ls_item_del-adm_id
          AND drugdes = @ls_item_del-matnr
          INTO TABLE @DATA(ls_phar_rfnd1_del).
          APPEND LINES OF ls_phar_rfnd1_del TO lt_phar_rfnd1_del.
          CLEAR : ls_phar_rfnd1_del.

        ELSEIF ls_item_del-bill_type = 'SPRE'.
          SELECT * FROM zipd_spr_item WHERE patientid = @ls_item_del-patient_id
          AND adm_id = @ls_item_del-adm_id
          AND matnr = @ls_item_del-matnr
          INTO TABLE @ls_spr_item_del.
          APPEND LINES OF  ls_spr_item_del TO lt_spr_item_del.
          CLEAR : ls_spr_item_del.

        ENDIF.
      ENDLOOP.
    ENDIF.
    IF lt_phar_item_del IS NOT INITIAL.
      DELETE zphr_drug_itm FROM TABLE @lt_phar_item_del.
      DELETE zphrfnd_partial FROM TABLE @lt_phar_rfnd_del.
      DELETE zphar_rfnd_item FROM TABLE @lt_phar_rfnd1_del.
      IF sy-subrc = 0.
        report_success-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-success
                                                         text       = | Pharmacy Item Deleted  | ).

        APPEND report_success  TO reported-zhims_i_ipd_postbill_hd.
        CLEAR: report_success.
      ENDIF.
    ENDIF.
    IF  lt_spr_item_del IS NOT INITIAL.
      DELETE zipd_spr_item FROM TABLE @lt_spr_item_del.
      IF sy-subrc = 0.
        report_success-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-success
                                                         text       = | Service Package Item Deleted  | ).

        APPEND report_success  TO reported-zhims_i_ipd_postbill_hd.
        CLEAR: report_success.
      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_spr_h DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS earlynumbering_cba_spr FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_spr_hd\_spr.
    METHODS calculatetotalamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_spr~calculatetotalamount.

    METHODS chargeclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_spr~chargeclassify.

    METHODS defaultforcreate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_spr~defaultforcreate.

    METHODS flags FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_spr~flags.

    METHODS payerclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_spr~payerclassify.

    METHODS valid_spr_amt FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_spr~valid_spr_amt.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_spr_h IMPLEMENTATION.

  METHOD earlynumbering_cba_spr.
    SELECT sprno AS sprno, patientid AS patientid, slno AS slno FROM zipd_spritem_dt
    FOR ALL ENTRIES IN @entities
    WHERE patientid = @entities-patientid
    INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zipd_spr_item-slno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patientid
       INTO @DATA(lv_itemno_dt).

      SELECT MAX( slno ) FROM zipd_spr_item
            WHERE patientid = @ls_final_key-patientid
            INTO @DATA(lv_itemno_db).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).
        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        lv_itemno += 1.

        ls_item-slno = lv_itemno.
        ls_item-patientid = ls_final_key-patientid.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key )
                        TO mapped-zhims_i_ipd_postbill_spr.

      ENDLOOP.
      CLEAR : lv_itemno_db.

    ENDLOOP.
  ENDMETHOD.

  METHOD calculatetotalamount.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2.
    READ ENTITY IN LOCAL MODE
     zhims_i_ipd_postbill_spr
     ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lv_item).
    LOOP AT lv_item INTO DATA(ls_item).
      IF ls_item-zqty IS NOT INITIAL.
        ls_item-amt = ( ls_item-charge * ls_item-zqty ) + lv_total_amt.
      ELSE.
        ls_item-amt = 0.
      ENDIF.


      MODIFY ENTITY IN LOCAL MODE
         zhims_i_ipd_postbill_spr
         UPDATE FIELDS ( amt cuky_field )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
                     amt = ls_item-amt
                     cuky_field = 'INR'
                     %control = VALUE #(

                    amt    = if_abap_behv=>mk-on
                    cuky_field = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD chargeclassify.
    DATA: lv_charge   TYPE zhims_i_ipd_postbill_spr-charge,
          lv_cuky     TYPE zhims_i_ipd_postbill_spr-cuky_field,
          lv_bed      TYPE zhims_i_ipd_postbill_spr-bedno,
          lv_bedty    TYPE zhims_i_ipd_postbill_spr-bedtyp,
          lv_ratetype TYPE zi_payer_bed_item-ratetype.
    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).


    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_spr_hd BY \_spr ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr_item).



    LOOP AT lt_spr_item INTO DATA(ls_spr_item) WHERE charge IS INITIAL.

      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
      WHERE customerid = @ls_spr_item-patientid
      INTO @DATA(lv_location).

      SELECT SINGLE * FROM zipd_bed
      WHERE adm_id = @ls_spr_item-adm_id
      AND patient_id = @ls_spr_item-patientid
      INTO @DATA(ls_bhdr).


*      SELECT MAX( sl_no ) FROM zipd_bed_item
*      WHERE adm_id = @ls_spr_item-adm_id
*      AND patient_id = @ls_spr_item-patientid
*      AND fromdt LE @ls_spr_item-zdate
*      AND ( todt GE @ls_spr_item-zdate OR todt LT @ls_spr_item-zdate )
*      INTO @DATA(max_sl).

      SELECT MAX( sl_no ) FROM zipd_bed_item      "Changed By Sudipta- 17.03.25
      WHERE adm_id = @ls_spr_item-adm_id
      AND patient_id = @ls_spr_item-patientid
      AND fromdt LE @ls_spr_item-zdate
      AND ( todt GE @ls_spr_item-zdate OR todt LT @ls_spr_item-zdate )
      INTO @DATA(max_sl).

      SELECT SINGLE * FROM zipd_bed_item
      WHERE adm_id = @ls_spr_item-adm_id
      AND patient_id = @ls_spr_item-patientid
      AND sl_no = @max_sl
      INTO @DATA(ls_bed).

      SELECT SINGLE * FROM zipd_adm
      WHERE adm_id = @ls_spr_item-adm_id
      AND patient_id = @ls_spr_item-patientid
      INTO @DATA(ls_payer).

      SELECT SINGLE * FROM zpayer_rate_hd
       WHERE payer = @ls_payer-payer
       AND uhid = @ls_payer-payerid
       INTO @DATA(ls_payhd).

      SELECT SINGLE * FROM zpayer_rate_itm
      WHERE payer = @ls_payhd-payer
      AND uhid = @ls_payhd-uhid
      AND matnr = @ls_spr_item-matnr
      AND validfo <= @ls_spr_item-zdate             "changed for validate date range on 28.08.25
      AND validto >= @ls_spr_item-zdate
      AND location = @lv_location
*      AND matgrp = @ls_spr_item-matgrp
      INTO @DATA(ls_spr_rate).

      IF ls_spr_rate IS INITIAL.
        SELECT SINGLE * FROM zpayer_rate_itm
        WHERE payer = @ls_payer-payer
        AND uhid IS INITIAL
        AND matnr = @ls_spr_item-matnr
        AND validfo <= @ls_spr_item-zdate             "changed for validate date range on 28.08.25
        AND validto >= @ls_spr_item-zdate
        AND location = @lv_location
        INTO @ls_spr_rate.

      ENDIF.

      IF ls_bed-todt LE ls_spr_item-zdate.
        IF ls_bed-changablebedid IS NOT INITIAL.
          lv_bed = ls_bed-changablebedid.
          lv_bedty = ls_bed-changablebed.
          IF ls_bed-chgbl_rate_typ IS NOT INITIAL.
            lv_ratetype = to_upper( ls_bed-chgbl_rate_typ ).  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
            WHERE payer = @ls_payhd-payer
            AND uhid = @ls_payhd-uhid
            AND bedid = @ls_bed-changablebedid
            INTO @DATA(ls_ratetype).
            IF ls_ratetype IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_bed-changablebedid
              INTO @ls_ratetype.
            ENDIF.
            lv_ratetype = to_upper( ls_ratetype-ratetype ).
          ENDIF.
        ELSE.
          lv_bed = ls_bed-presentbedid.
          lv_bedty = ls_bed-presentbed.


          IF ls_bed-pre_rate_typ IS NOT INITIAL.
            lv_ratetype = to_upper( ls_bed-pre_rate_typ ).  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
            WHERE payer = @ls_payhd-payer
            AND uhid = @ls_payhd-uhid
            AND bedid = @ls_bed-presentbedid
            INTO @DATA(ls_ratetype2).

            IF ls_ratetype2 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_bed-presentbedid
              INTO @ls_ratetype2.
            ENDIF.

            lv_ratetype = to_upper( ls_ratetype2-ratetype ).
          ENDIF.
        ENDIF.

        IF  lv_ratetype = 'ICU'.
          lv_charge = ls_spr_rate-rate2.
        ELSEIF lv_ratetype = 'GENERAL'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'GENERAL CRIB'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'DAY CARE'.
          lv_charge = ls_spr_rate-rate3.
        ELSEIF lv_ratetype = 'DOUBLE ROOM'.
          lv_charge = ls_spr_rate-rate4.
        ELSEIF lv_ratetype = 'SINGLE ROOM'.
          lv_charge = ls_spr_rate-rate5.
        ELSEIF lv_ratetype = 'SUITE'.
          lv_charge = ls_spr_rate-rate6.
        ELSEIF lv_ratetype = 'ISOLATED WARD'.
          lv_charge = ls_spr_rate-rate7.
          """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
        ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
          lv_charge = ls_spr_rate-geisorate.
        ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
          lv_charge = ls_spr_rate-pvtisorate.
        ELSEIF lv_ratetype = 'NURSERY'.
          lv_charge = ls_spr_rate-nursrate.
        ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
          lv_charge = ls_spr_rate-paedwrdrate.
        ELSEIF lv_ratetype = 'PICU'.
          lv_charge = ls_spr_rate-picurate.
        ELSEIF lv_ratetype = 'NICU'.
          lv_charge = ls_spr_rate-nicurate.
        ELSEIF lv_ratetype = 'ICU LEVEL 1'.
          lv_charge = ls_spr_rate-iculrate.
        ELSEIF lv_ratetype = 'BURN UNIT'.
          lv_charge = ls_spr_rate-burnrate.
        ENDIF.


      ELSEIF ls_bed-presentbedid IS NOT INITIAL AND ls_bed-sl_no NE '3301'.
        lv_bed = ls_bed-presentbedid.
        lv_bedty = ls_bed-presentbed.


        IF ls_bed-pre_rate_typ IS NOT INITIAL.
          lv_ratetype = to_upper( ls_bed-pre_rate_typ ).  "changed by sudipta on 30.07.25

        ELSE.
          SELECT SINGLE * FROM zbed_master
          WHERE payer = @ls_payhd-payer
          AND uhid = @ls_payhd-uhid
          AND bedid = @ls_bed-presentbedid
          INTO @ls_ratetype2.

          IF ls_ratetype2 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
            SELECT SINGLE * FROM zbed_master
            WHERE payer = @ls_payer-payer
            AND uhid IS INITIAL
            AND bedid = @ls_bed-presentbedid
            INTO @ls_ratetype2.
          ENDIF.

          lv_ratetype = to_upper( ls_ratetype2-ratetype ).

        ENDIF.

        IF  lv_ratetype = 'ICU'.
          lv_charge = ls_spr_rate-rate2.
        ELSEIF lv_ratetype = 'GENERAL'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'GENERAL CRIB'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'DAY CARE'.
          lv_charge = ls_spr_rate-rate3.
        ELSEIF lv_ratetype = 'DOUBLE ROOM'.
          lv_charge = ls_spr_rate-rate4.
        ELSEIF lv_ratetype = 'SINGLE ROOM'.
          lv_charge = ls_spr_rate-rate5.
        ELSEIF lv_ratetype = 'SUITE'.
          lv_charge = ls_spr_rate-rate6.
        ELSEIF lv_ratetype = 'ISOLATED WARD'.
          lv_charge = ls_spr_rate-rate7.
          """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
        ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
          lv_charge = ls_spr_rate-geisorate.
        ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
          lv_charge = ls_spr_rate-pvtisorate.
        ELSEIF lv_ratetype = 'NURSERY'.
          lv_charge = ls_spr_rate-nursrate.
        ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
          lv_charge = ls_spr_rate-paedwrdrate.
        ELSEIF lv_ratetype = 'PICU'.
          lv_charge = ls_spr_rate-picurate.
        ELSEIF lv_ratetype = 'NICU'.
          lv_charge = ls_spr_rate-nicurate.
        ELSEIF lv_ratetype = 'ICU LEVEL 1'.
          lv_charge = ls_spr_rate-iculrate.
        ELSEIF lv_ratetype = 'BURN UNIT'.
          lv_charge = ls_spr_rate-burnrate.
        ENDIF.

*      ELSEIF ls_payer-chgbl_bed_typ IS NOT INITIAL.
      ELSEIF ls_payer-alloc_bed IS NOT INITIAL.
        lv_bed = ls_bhdr-bed_id.
        lv_bedty = ls_bhdr-bed_type.

        IF ls_payer-chgbl_rate_typ IS NOT INITIAL.
          lv_ratetype = ls_payer-chgbl_rate_typ.  "changed by sudipta on 30.07.25

        ELSE.
          SELECT SINGLE * FROM zbed_master
            WHERE payer = @ls_payhd-payer
            AND uhid = @ls_payhd-uhid
            AND bedid = @ls_payer-alloc_bed
            INTO @DATA(ls_ratetype3).

          IF ls_ratetype3 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
            SELECT SINGLE * FROM zbed_master
            WHERE payer = @ls_payer-payer
            AND uhid IS INITIAL
            AND bedid = @ls_payer-alloc_bed
            INTO @ls_ratetype3.
          ENDIF.

*          lv_ratetype = to_upper( ls_payer-chgbl_bed_typ ).
          lv_ratetype = to_upper( ls_ratetype3-ratetype ).
**********************************************************************************************************
        ENDIF.
        IF  lv_ratetype = 'ICU'.
          lv_charge = ls_spr_rate-rate2.
        ELSEIF lv_ratetype = 'GENERAL'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'GENERAL CRIB'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
          lv_charge = ls_spr_rate-rate1.
        ELSEIF lv_ratetype = 'DAY CARE'.
          lv_charge = ls_spr_rate-rate3.
        ELSEIF lv_ratetype = 'DOUBLE ROOM'.
          lv_charge = ls_spr_rate-rate4.
        ELSEIF lv_ratetype = 'SINGLE ROOM'.
          lv_charge = ls_spr_rate-rate5.
        ELSEIF lv_ratetype = 'SUITE'.
          lv_charge = ls_spr_rate-rate6.
        ELSEIF lv_ratetype = 'ISOLATED WARD'.
          lv_charge = ls_spr_rate-rate7.
          """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
        ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
          lv_charge = ls_spr_rate-geisorate.
        ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
          lv_charge = ls_spr_rate-pvtisorate.
        ELSEIF lv_ratetype = 'NURSERY'.
          lv_charge = ls_spr_rate-nursrate.
        ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
          lv_charge = ls_spr_rate-paedwrdrate.
        ELSEIF lv_ratetype = 'PICU'.
          lv_charge = ls_spr_rate-picurate.
        ELSEIF lv_ratetype = 'NICU'.
          lv_charge = ls_spr_rate-nicurate.
        ELSEIF lv_ratetype = 'ICU LEVEL 1'.
          lv_charge = ls_spr_rate-iculrate.
        ELSEIF lv_ratetype = 'BURN UNIT'.
          lv_charge = ls_spr_rate-burnrate.
        ENDIF.


      ENDIF.
      ls_spr_item-zqty = 1.
      ls_spr_item-quan_field = 'EA'.
      ls_spr_item-amt = lv_charge * ls_spr_item-zqty.

      MODIFY ENTITY IN LOCAL MODE
      zhims_i_ipd_postbill_spr
      UPDATE FIELDS ( bedno bedtyp charge zqty quan_field amt matgrp matnr )
        WITH VALUE #( (
                        %key = ls_spr_item-%key
                        %is_draft = ls_spr_item-%is_draft
                        bedno = lv_bed
                        bedtyp = lv_bedty
                        charge = lv_charge
                        zqty = ls_spr_item-zqty
                        quan_field = ls_spr_item-quan_field
                        amt = ls_spr_item-amt
                        matgrp = ls_spr_rate-matgrp
                        matnr = ls_spr_rate-matnr
                        %control = VALUE #(

                        bedno = if_abap_behv=>mk-on
                        bedtyp = if_abap_behv=>mk-on
                        charge = if_abap_behv=>mk-on
                        zqty = if_abap_behv=>mk-on
                        quan_field = if_abap_behv=>mk-on
                        matgrp = if_abap_behv=>mk-on
                        matnr = if_abap_behv=>mk-on
                        amt = if_abap_behv=>mk-on   ) ) ).
      CLEAR: ls_spr_item, lv_ratetype,ls_ratetype, ls_ratetype2, ls_ratetype3.

    ENDLOOP.

  ENDMETHOD.

  METHOD defaultforcreate.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_spr ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_spr_item).
    IF lt_spr_item IS NOT INITIAL.
      MODIFY ENTITY IN LOCAL MODE
       zhims_i_ipd_postbill_spr
       UPDATE FIELDS ( cuky_field quan_field zqty )
       WITH VALUE #(  FOR <fs_res_spr> IN lt_spr_item
       (
         %tky = <fs_res_spr>-%tky
         cuky_field = 'INR'
         zqty = 1
         quan_field = 'EA'
         %control-cuky_field = if_abap_behv=>mk-on
         %control-zqty = if_abap_behv=>mk-on
         %control-quan_field = if_abap_behv=>mk-on
        ) )
       REPORTED DATA(reported11)
       FAILED DATA(failed1)
       MAPPED DATA(mapped1).
    ENDIF.
  ENDMETHOD.

  METHOD payerclassify.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_spr ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_spr_item).

    IF lt_spr_item IS NOT INITIAL.
      DATA(ls_spr_item1) = lt_spr_item[ 1 ].
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_spr_item1-adm_id
      INTO @DATA(ls_adm).
      SELECT SINGLE * FROM zipd_spr WHERE adm_id = @ls_spr_item1-adm_id AND patientid = @ls_spr_item1-patientid
      AND sprno = @ls_spr_item1-sprno
      INTO @DATA(ls_spr_hd).
    ENDIF.




    LOOP AT lt_spr_item INTO DATA(ls_spr_item).

      MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_spr
      UPDATE FIELDS ( payer payerdes payeruhid )
      WITH VALUE #( (
                      %key = ls_spr_item-%key
                      %is_draft = ls_spr_item-%is_draft
*                      zdate = ls_spr_hd-zdate
                      payer = ls_adm-payer
                      payerdes = ls_adm-payeruhid
                      payeruhid = ls_adm-payerid
                      %control = VALUE #(

                      payer    = if_abap_behv=>mk-on
                      payerdes    = if_abap_behv=>mk-on
                      payeruhid = if_abap_behv=>mk-on
                ) ) ) .


    ENDLOOP.


  ENDMETHOD.

  METHOD valid_spr_amt.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_postbill_spr.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_postbill_spr.
    DATA lv_exqty TYPE i.
    DATA it_service TYPE STANDARD TABLE OF zipd_spr_item .
    DATA error_name TYPE sxco_ad_object_name.
    READ ENTITY IN LOCAL MODE
       zhims_i_ipd_postbill_spr ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_service).
    MOVE-CORRESPONDING lt_service TO it_service.
    SORT it_service BY matnr.
    DATA(total_row)  = lines( it_service ).

    LOOP AT lt_service INTO DATA(ls_item)  .
      IF ls_item-amt LE 0.
        error_name =  'Amount'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = | Maintain the { ls_item-sarvpackage } price | ).

        APPEND report_error  TO reported-zhims_i_ipd_postbill_spr.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_ipd_postbill_spr.
        CLEAR: failed_error.

      ENDIF.
      LOOP AT it_service INTO DATA(wa_ser) WHERE matnr = ls_item-matnr.
        DATA lv_count TYPE i.
        lv_count += 1.
        IF lv_count = 2.
          error_label = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-information
                                                       text       = | Duplicate { wa_ser-sarvpackage } Entry | ).
          APPEND report_error  TO reported-zhims_i_ipd_postbill_spr.
          CLEAR: report_error.

        ENDIF.
      ENDLOOP.
      CLEAR : lv_count.
    ENDLOOP.
  ENDMETHOD.

  METHOD flags.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
         ENTITY zhims_i_ipd_postbill_spr ALL FIELDS WITH
         CORRESPONDING #( keys )
         RESULT DATA(lt_spr_item).

    LOOP AT lt_spr_item INTO DATA(ls_item).

*      ls_item-zadd = 'W'.
*      ls_item-display = abap_true.


      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_spr
         UPDATE FIELDS ( zadd display )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
                         zadd = ls_item-zadd
                         display = ls_item-display
                     %control = VALUE #(
                    zadd    = if_abap_behv=>mk-on
                    display = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.


    METHODS flags FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_med~flags.

    METHODS netamtchild FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_med~netamtchild.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_med~calculatenetamt.
ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_med IMPLEMENTATION.

  METHOD flags.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
  ENTITY zhims_i_ipd_postbill_med
  FIELDS ( zadd display )
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_drugs2).


    LOOP AT it_drugs2 INTO DATA(ls_item).

      ls_item-zadd = 'W'.
*      ls_item-display = abap_true.


      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_med
         UPDATE FIELDS ( zadd display )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
                         zadd = ls_item-zadd
                         display = ls_item-display
                     %control = VALUE #(
                    zadd    = if_abap_behv=>mk-on
                    display = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD netamtchild.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2.

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
  ENTITY zhims_i_ipd_postbill_med_hd BY \_med
  FIELDS ( zrate zqty zdisc_per  znet_amt zdisc_amt cuky_field )
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_drugs2).


    LOOP AT it_drugs2 INTO DATA(ls_item).
      IF ls_item-zqty IS NOT INITIAL.
        lv_total_amt = ( ls_item-zrate * ls_item-zqty ) .
      ELSE.
        lv_total_amt = 0.
      ENDIF.
      ls_item-zdisc_amt = ( lv_total_amt * ( ls_item-zdisc_per / 100 ) ).
      ls_item-znet_amt = lv_total_amt - ls_item-zdisc_amt.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_med
         UPDATE FIELDS ( znet_amt zdisc_amt )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
                         zdisc_amt = ls_item-zdisc_amt
                         znet_amt = ls_item-znet_amt
                     %control = VALUE #(
                    znet_amt    = if_abap_behv=>mk-on
                    zdisc_amt = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.


  METHOD calculatenetamt.

*    DATA : it_pharbill TYPE STANDARD TABLE OF zhims_i_phar_bill WITH UNIQUE SORTED KEY key COMPONENTS zpatientid zpharbillno admid.
*    it_pharbill = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING zpatientid = zpatientid zpharbillno = zpharbillno admid = admid ).

    MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_med_hd
    EXECUTE recalcnetamt
    FROM CORRESPONDING #( keys ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_med_h DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    CONSTANTS: c_min_ph  TYPE i VALUE 10000000,
               c_max     TYPE i VALUE 19999999,
               c_code_ph TYPE char03 VALUE 'PH'.
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_med_hd\_med.

    METHODS recalcnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_postbill_med_hd~recalcnetamt.

    METHODS latest_id FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_med_hd~latest_id.

    METHODS setbed FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_med_hd~setbed.

    METHODS set_date_time FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_med_hd~set_date_time.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_med_hd~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_med_h IMPLEMENTATION.

  METHOD earlynumbering_cba_med.

    "Drug Item No.
    DATA lv_itemno TYPE zphr_drug_itm-itm_no.
    SELECT zpatient_id AS pat_id, itm_no AS slno, zphar_bill_no AS bill_no, adm_id AS adm_id FROM zphr_drug_itmdt
      FOR ALL ENTRIES IN @entities
      WHERE zphar_bill_no = @entities-zphar_bill_no
      AND zpatient_id = @entities-zpatient_id
      AND adm_id      = @entities-adm_id
       INTO TABLE @DATA(lt_tab_draft).

    SELECT zpatient_id AS pat_id, zphar_bill_no AS bill_no, itm_no AS slno, adm_id AS adm_id  FROM zphr_drug_itm
     FOR ALL ENTRIES IN @entities
     WHERE zphar_bill_no = @entities-zphar_bill_no
     AND zpatient_id = @entities-zpatient_id
     AND adm_id      = @entities-adm_id
      INTO TABLE @DATA(lt_tab_db).
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
         WHERE bill_no = @ls_final_key-zphar_bill_no
         INTO @DATA(lv_itemno_db) .

      SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
      WHERE  bill_no = @ls_final_key-zphar_bill_no
      INTO @DATA(lv_itemno_draft) .


      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          IF lv_itemno_draft IS NOT INITIAL AND lv_itemno_draft GT lv_itemno_db .
            lv_itemno = lv_itemno_draft + 1.
          ELSE.
            lv_itemno = lv_itemno_db + 1.
          ENDIF.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-itm_no = lv_itemno.
        ls_item-zpatient_id = ls_final_key-zpatient_id.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_ipd_postbill_med.

      ENDLOOP.
    ENDLOOP.
    CLEAR lv_itemno_db.
  ENDMETHOD.

  METHOD recalcnetamt.

    TYPES: BEGIN OF ty_total,
             rcpt      TYPE zhims_i_phar_bill-zrcptamt,
             netprice  TYPE zhims_i_phar_bill-znetamt,
             discprice TYPE zhims_i_phar_bill-zdiscamt,
             cuky      TYPE zhims_i_phar_bill-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .

    DATA: lv_netprice   TYPE zhims_i_phar_bill-znetamt,
          lv_discprice  TYPE zhims_i_phar_bill-zdiscamt,
          lv_grossprice TYPE zhims_i_phar_bill-zgrossamt,
          lv_rcpt       TYPE zhims_i_phar_bill-zrcptamt,
          lv_cuky       TYPE zhims_i_phar_bill-cukyfield.


    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_med_hd
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_med_hd BY \_med
    FIELDS ( stlocation zrate zqty zdisc_per  znet_amt zdisc_amt cuky_field cancel_rsn )
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_drugs).


    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
*
      LOOP AT it_drugs ASSIGNING FIELD-SYMBOL(<wa_drugs>)
                                 USING KEY entity
                                 WHERE zpatient_id = <wa_bills>-zpatient_id
                                 AND zphar_bill_no = <wa_bills>-zphar_bill_no
                                 AND adm_id = <wa_bills>-adm_id
                                 AND stlocation = 'KLIP'
                                 AND cancel_rsn IS INITIAL.

        APPEND VALUE #(   netprice = <wa_drugs>-znet_amt discprice = <wa_drugs>-zdisc_amt cuky = <wa_drugs>-cuky_field )
        TO lt_total.
      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netprice  += <ls_total>-netprice.
        lv_discprice += <ls_total>-discprice.
        lv_rcpt += <ls_total>-rcpt.
        <wa_bills>-cuky_field = <ls_total>-cuky.

      ENDLOOP.

      <wa_bills>-znet_amt  = lv_netprice.
      <wa_bills>-zdisc_amt = lv_discprice.
      <wa_bills>-zdue_amt  = lv_netprice - lv_rcpt.
      <wa_bills>-zgross_amt = lv_netprice + lv_discprice.
      <wa_bills>-zrcpt_amt = lv_rcpt.
      MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_med_hd
      UPDATE FIELDS ( znet_amt zdisc_amt zgross_amt zrcpt_amt cuky_field zdue_amt )
      WITH CORRESPONDING #( it_bills ).


    ENDLOOP.
  ENDMETHOD.

*  METHOD recancelnetamt.
*   TYPES: BEGIN OF ty_total,
*             netprice        TYPE zhims_i_phar_bill-znetamt,
*             discprice       TYPE zhims_i_phar_bill-zdiscamt,
*             cancelnetprice  TYPE zhims_i_phar_bill-znetamt,
*             canceldiscprice TYPE zhims_i_phar_bill-zdiscamt,
*             cancelcuky      TYPE zhims_i_phar_bill-cukyfield,
*           END OF ty_total.
*    DATA: lt_total TYPE TABLE OF ty_total .
*    DATA: itemcancelprice TYPE zhims_i_phar_bill-znetamt,
*          itemnetprice    TYPE zhims_i_phar_bill-znetamt,
*          itemdisccancel  TYPE zhims_i_phar_bill-zdiscamt,
*          itemdisc        TYPE zhims_i_phar_bill-zdiscamt.
*    DATA: lv_netprice        TYPE zhims_i_phar_bill-znetamt,
*          lv_discprice       TYPE zhims_i_phar_bill-zdiscamt,
*          lv_netcancelprice  TYPE zhims_i_phar_bill-znetamt,
*          lv_disccancelprice TYPE zhims_i_phar_bill-zdiscamt,
*          lv_grossprice      TYPE zhims_i_phar_bill-zgrossamt,
*          lv_rcpt            TYPE zhims_i_phar_bill-zrcptamt,
*          lv_cuky            TYPE zhims_i_phar_bill-cukyfield.
*
*
*    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
*    ENTITY zhims_i_ipd_postbill_med_hd
*    ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(it_bills).
*
*    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
*    ENTITY zhims_i_ipd_postbill_med_hd BY \_med
*    ALL FIELDS
*    WITH CORRESPONDING #( it_bills )
*    RESULT DATA(it_drugs).
*
*    CLEAR : lt_total.
*
*    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
**
*      LOOP AT it_drugs ASSIGNING FIELD-SYMBOL(<wa_drugs>)
*                                 USING KEY entity
*                                 WHERE zpatient_id = <wa_bills>-zpatient_id
*                                 AND zphar_bill_no = <wa_bills>-zphar_bill_no
*                                 AND adm_id = <wa_bills>-adm_id
*                                 AND stlocation = 'KLIP'
*                                 .
**        IF <wa_drugs>-cancel_rsn = ''.
*        IF <wa_drugs>-cancel = 'CANCEL'.
*          itemcancelprice = <wa_drugs>-znetamt.
*          itemdisccancel  = <wa_drugs>-zdiscamt.
*
*        ELSE.
*          itemnetprice = <wa_drugs>-znetamt.
*          itemdisc     = <wa_drugs>-zdiscamt.
*
*        ENDIF.
*        APPEND VALUE #(   cancelnetprice = itemcancelprice canceldiscprice = itemdisccancel cancelcuky = <wa_drugs>-cukyfield
*                          netprice       = itemnetprice    discprice = itemdisc ) TO lt_total.
*        CLEAR : itemcancelprice, itemdisccancel , itemnetprice , itemdisc.
*
*      ENDLOOP.
*      LOOP AT it_drugsipd ASSIGNING FIELD-SYMBOL(<wa_drugsipd>)
*                           USING KEY entity
*                           WHERE zpatientid = <wa_bills>-zpatientid
*                           AND zpharbillno = <wa_bills>-zpharbillno
*                           AND admid = <wa_bills>-admid
*                           AND stlocation = 'KLIP'
*                           .
**        IF <wa_drugs>-cancel_rsn = ''.
*        IF <wa_drugsipd>-cancel = 'CANCEL'.
*          itemcancelprice = <wa_drugsipd>-znetamt.
*          itemdisccancel  = <wa_drugsipd>-zdiscamt.
*        ELSE.
*          itemnetprice = <wa_drugsipd>-znetamt.
*          itemdisc     = <wa_drugsipd>-zdiscamt.
*        ENDIF.
*        APPEND VALUE #(   cancelnetprice = itemcancelprice canceldiscprice = itemdisccancel cancelcuky = <wa_drugsipd>-cukyfield
*                          netprice       = itemnetprice    discprice = itemdisc ) TO lt_total.
*        CLEAR : itemcancelprice, itemdisccancel , itemnetprice , itemdisc.
*      ENDLOOP.
**      LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_rcpt>)
**                        USING KEY entity
**                        WHERE zpatientid = <wa_bills>-zpatientid
**                        AND zpharbillno = <wa_bills>-zpharbillno
**                        AND admid = <wa_bills>-admid
**                        .
**
**        APPEND VALUE #(   rcpt = <wa_rcpt>-zamt  cuky = <wa_rcpt>-cuky )
**        TO lt_total.
**      ENDLOOP.
*      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).
*
*        lv_netcancelprice  += <ls_total>-cancelnetprice.
*        lv_disccancelprice += <ls_total>-canceldiscprice.
*        lv_netprice        += <ls_total>-netprice.
*        lv_discprice       += <ls_total>-discprice.
*        <wa_bills>-cukyfield = <ls_total>-cancelcuky.
*
*      ENDLOOP.
*      <wa_bills>-zcancel_amt = lv_netcancelprice.
*      <wa_bills>-znetamt  = lv_netprice.
*      <wa_bills>-zdiscamt = lv_discprice.
**      <wa_bills>-zdueamt  = lv_netprice - lv_rcpt.
**      <wa_bills>-zgrossamt = lv_netprice + lv_discprice.
*      <wa_bills>-zrcptamt = lv_rcpt.
*      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
*      ENTITY zhims_i_phar_bill
*      UPDATE FIELDS ( znetamt zdiscamt cukyfield zcancel_amt )
*      WITH CORRESPONDING #( it_bills ).
*    ENDLOOP.
*  ENDMETHOD.


  METHOD latest_id.
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_med_hd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar)
   .
    LOOP AT lt_phar INTO DATA(ls_phar).
      ls_phar-cuky_field = 'INR'.

      SELECT SINGLE payeruhid  FROM zipd_adm WHERE adm_id = @ls_phar-adm_id
      INTO @DATA(lv_ipd_pname).

      payername = lv_ipd_pname.
      SELECT SINGLE admpack, noday_stay, pack_amount, dbillfrom, dbillto FROM zipd_adm_pack_hd
      WHERE adm_id = @ls_phar-adm_id
      AND dbillfrom LE @ls_phar-zdate
      AND dbillto   GE @ls_phar-zdate
      INTO @DATA(ls_package).
      IF ls_package IS NOT INITIAL.
        DATA(fromdate) = | { ls_package-dbillfrom DATE = USER } |.
        DATA(todate) = | { ls_package-dbillto DATE = USER } |.

        packagedetails = | { ls_package-admpack } Amount of { ls_package-pack_amount } No of day(s) { ls_package-noday_stay }, From { fromdate } to { todate } |.
      ENDIF.
      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_phar-adm_id
*        AND fromdt LE @ls_phar-zdate
*        AND todt   GE @ls_phar-zdate
      INTO  @DATA(max_slno).
      SELECT SINGLE presentbedid , changablebedid FROM zipd_bed_item WHERE adm_id = @ls_phar-adm_id
                                                                     AND sl_no = @max_slno
                                                                     AND sl_no NE 3301
                                                                     INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_phar-adm_id
      INTO @presentbed.
      ENDIF.




      SELECT SINGLE bill_phar FROM zipd_adm WHERE adm_id = @ls_phar-adm_id INTO @DATA(bill_st).

      MODIFY ENTITIES OF zhims_i_ipd_postbill_hd
      IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_med_hd
       UPDATE
        FIELDS ( zipd_patient_id zcust_status bedid payername packagedets cuky_field zbill_setlmnt ) WITH
          VALUE #(  (
                        %key          = ls_phar-%key
                        %is_draft     = ls_phar-%is_draft
                        zipd_patient_id = ls_phar-adm_id
                        zcust_status  = lv_ipdstat
                        bedid         = presentbed
                        packagedets   = packagedetails
                        payername     = payername
                        cuky_field = ls_phar-cuky_field
                        zbill_setlmnt = bill_st
                      %control = VALUE #(
                         zipd_patient_id = if_abap_behv=>mk-on

                         zbill_setlmnt  = if_abap_behv=>mk-on

                         zcust_status      = if_abap_behv=>mk-on
                         bedid         = if_abap_behv=>mk-on
                         packagedets   = if_abap_behv=>mk-on
                         payername     = if_abap_behv=>mk-on
                         cuky_field     = if_abap_behv=>mk-on

                       ) ) ).

    ENDLOOP.
  ENDMETHOD.

  METHOD setbed.
    DATA:
      lv_effdate TYPE zhims_i_phar_bill-zeffdate,
      lv_efftime TYPE zhims_i_phar_bill-zefftime.
    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.


    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE "ZHIMS_I_PHAR_BILL
    ENTITY zhims_i_ipd_postbill_med_hd  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(pharbillhdr)
    FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      IF ls_pharbillhdr-zeff_date IS NOT INITIAL.
        lv_effdate = ls_pharbillhdr-zeff_date.
      ELSE.
        lv_effdate = systime_date.
      ENDIF.

      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-adm_id
                                              AND sl_no NE 3301
                                              AND fromdt LE @lv_effdate
                                              AND todt   GE @lv_effdate
      INTO  @DATA(max_slno).

      IF max_slno IS INITIAL.
        DATA lv_slno TYPE zipd_bed_item-sl_no.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-adm_id
        AND sl_no NE 3301
        INTO  @DATA(max_slno1).
        lv_slno = max_slno1.
      ELSE.
        lv_slno = max_slno.
      ENDIF.
      SELECT SINGLE presentbedid , changablebedid FROM zipd_bed_item WHERE adm_id = @ls_pharbillhdr-adm_id
                                                                     AND sl_no = @lv_slno
                                                                     AND sl_no NE 3301
                                                                     INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_pharbillhdr-adm_id
      INTO @presentbed.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_med_hd
       UPDATE
       FIELDS (  bedid zdate ) WITH
         VALUE #(  (
                       %key      = ls_pharbillhdr-%key
                       %is_draft = ls_pharbillhdr-%is_draft
                       bedid     = presentbed
                       zdate     = ls_pharbillhdr-zeff_date
                    %control = VALUE #(
                       zdate       = if_abap_behv=>mk-on
                       bedid       = if_abap_behv=>mk-on
                      ) ) ).
      CLEAR presentbed.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_date_time.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_bill, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_bill,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_bill,
          lv_effdate    TYPE zhims_i_phar_bill-zeffdate,
          lv_efftime    TYPE zhims_i_phar_bill-zefftime.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
 ENTITY zhims_i_ipd_postbill_med_hd  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(pharbillhdr)
 FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      IF ls_pharbillhdr-zeff_date IS NOT INITIAL.
        lv_effdate = ls_pharbillhdr-zeff_date.
      ELSE.
        lv_effdate = sys_date.
      ENDIF.
      IF ls_pharbillhdr-zeff_time IS NOT INITIAL.
        lv_efftime = ls_pharbillhdr-zeff_time.
      ELSE.
        lv_efftime = systime_local.
      ENDIF.

      SELECT SINGLE * FROM zhims_i_patient_reg WHERE customerid = @ls_pharbillhdr-zpatient_id INTO @DATA(lv_pat).
      MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_med_hd
       UPDATE
       FIELDS ( pat_name address pincode mobile zdate zeff_date zeff_time payername bedid packagedets zbased_on med_mov_doc  ) WITH
         VALUE #(  (
                       %key        = ls_pharbillhdr-%key
                       %is_draft   = ls_pharbillhdr-%is_draft
                       pat_name    = lv_pat-concatenated_name
                       address     = lv_pat-concatenated_add
                       pincode     = lv_pat-zpin_code
                       mobile      = lv_pat-zmob
                       zeff_date   = lv_effdate
                       zeff_time   = lv_efftime
                       zdate       = sys_date
                       zbased_on   = 'HMIS'
                       med_mov_doc = 'POSTED'
                    %control = VALUE #(
                       pat_name     = if_abap_behv=>mk-on
                       address      = if_abap_behv=>mk-on
                       pincode      = if_abap_behv=>mk-on
                       mobile       = if_abap_behv=>mk-on
                       zdate        = if_abap_behv=>mk-on
                       zeff_date    = if_abap_behv=>mk-on
                       zeff_time    = if_abap_behv=>mk-on
                       zbased_on    = if_abap_behv=>mk-on
                       med_mov_doc  = if_abap_behv=>mk-on

                      ) ) ).
    ENDLOOP.
  ENDMETHOD.



  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_postbill_med_hd.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_postbill_med_hd.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_med_hd
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_postbill_med_hd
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_postbill_med_hd.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_postbill_med_hd.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min_ph  TYPE i VALUE 10000000,
               c_max_ph  TYPE i VALUE 19999999,
               c_min_spr TYPE i VALUE 200000000,
               c_max_spr TYPE i VALUE 299999999,
               c_code_ph TYPE char03 VALUE 'PH'.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_postbill_hd RESULT result.
    METHODS fetch_patientdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_hd~fetch_patientdata.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_postbill_hd RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_postbill_hd RESULT result.
    METHODS precheck_cba_sprhd FOR PRECHECK
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_hd\_sprhd.
    METHODS earlynumbering_cba_sprhd FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_hd\_sprhd.
    METHODS earlynumbering_cba_doc FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_hd\_doc.
    METHODS earlynumbering_cba_delitem FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_hd\_delitem.

    METHODS earlynumbering_cba_medhd FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_hd\_medhd.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.



  METHOD earlynumbering_cba_medhd.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_bill, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_bill,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_bill.

    LOOP AT entities INTO DATA(entity).
      DATA lv_stlocation TYPE char13.
      SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
      SORT: lt_cust_status BY value_position.
      DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
      DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
      DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
      DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.
      SELECT FROM zvh_customerlocation FIELDS value_position, value_low INTO TABLE @DATA(lt_location).
      SORT: lt_location BY value_position.
      DATA(lv_kol) = lt_location[ 1 ]-value_low.
      DATA(lv_sili) = lt_location[ 2 ]-value_low.

      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @entity-patient_id
      INTO   @DATA(lv_location).


      IF lv_location = lv_kol.
        lv_stlocation = 'KLIP'.
      ELSEIF lv_location =  lv_sili.
        lv_stlocation = 'SLIP'.
      ENDIF.
      LOOP AT entity-%target INTO DATA(ls_medhd).
        SELECT MAX( zphar_bill_no ) FROM zpharmacy_bill INTO @DATA(max_ph_bill).
        SELECT SINGLE MAX( zphar_bill_no ) FROM zphar_hd_dt INTO @DATA(max_ph_bill_dt).
        DATA(id_max) = CONV i( max_ph_bill+2(8) ).
        DATA(id_max1) = CONV i( max_ph_bill_dt+2(8) ).

        IF id_max IS INITIAL AND id_max1 IS INITIAL.
          id_max = c_min_ph.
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

            ls_medhd-zphar_bill_no = |{ c_code_ph }|  && |{ id_max }| .
            ls_medhd-stlocation = lv_stlocation.
            APPEND VALUE #( %cid = ls_medhd-%cid %is_draft = ls_medhd-%is_draft  %key = ls_medhd-%key ) TO mapped-zhims_i_ipd_postbill_med_hd.

          ELSE.
            DATA: lv_object TYPE c LENGTH 10  VALUE  'ZPHR_BILL'.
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
                                                                             IMPORTING ev_number            = lv_number
                                                                                       ev_returned_quantity = lv_returned_quantity
                                                                                      ).
                SHIFT  lv_number LEFT DELETING LEADING '0'.
                ls_medhd-zphar_bill_no = |{ c_code_ph }|  && |{ lv_number }| .
                ls_medhd-stlocation = lv_stlocation.
                APPEND VALUE #( %cid = ls_medhd-%cid %is_draft = ls_medhd-%is_draft  %key = ls_medhd-%key ) TO mapped-zhims_i_ipd_postbill_med_hd.
              CATCH cx_number_ranges INTO DATA(lr_error).
            ENDTRY.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    CLEAR id_max.

  ENDMETHOD.


  METHOD fetch_patientdata.

    READ ENTITY IN LOCAL MODE
     zhims_i_ipd_postbill_hd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_postbill)  .

    DATA(lvpat_id) = lt_postbill[ 1 ]-patient_id.
    DATA(lvadm_id) =  lt_postbill[ 1 ]-adm_id.

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id = @lvadm_id AND patient_id = @lvpat_id
    INTO @DATA(ls_fbilhdr_dtl).
    LOOP AT lt_postbill INTO DATA(ls_item).
      MODIFY ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_postbill_hd
        UPDATE FIELDS ( either ipd_bill patname zdate  ztime  status tparefno statcount secamt gross_amount
                           befr_gross_amount  package_amount excess_amount service_charge disc_per zdisc_amt
                           znet_amt amount afterd_net_amount annex_gross_amount annex_service_charge annex_znet_amt
                           inadd_items non_sec_amt co_payment_amt approved gstin_no
                           cuky                   )
      WITH VALUE #( (
                         %key                   = ls_item-%key
                         %is_draft              = ls_item-%is_draft
                         either                 =  ls_fbilhdr_dtl-either
                         ipd_bill               =  ls_fbilhdr_dtl-ipd_bill
                         patname                =  ls_fbilhdr_dtl-patname
                         zdate                  =  ls_fbilhdr_dtl-zdate
                         ztime                  =  ls_fbilhdr_dtl-ztime
                         status                 =  ls_fbilhdr_dtl-status
                         tparefno               =  ls_fbilhdr_dtl-tparefno
                         statcount              =  ls_fbilhdr_dtl-statcount
                         secamt                 =  ls_fbilhdr_dtl-secamt
                         gross_amount           =  ls_fbilhdr_dtl-gross_amount
                         befr_gross_amount      =  ls_fbilhdr_dtl-befr_gross_amount
                         package_amount         =  ls_fbilhdr_dtl-package_amount
                         excess_amount          =  ls_fbilhdr_dtl-excess_amount
                         service_charge         =  ls_fbilhdr_dtl-service_charge
                         disc_per               =  ls_fbilhdr_dtl-disc_per
                         zdisc_amt              =  ls_fbilhdr_dtl-zdisc_amt
                         znet_amt               =  ls_fbilhdr_dtl-znet_amt
                         amount                 =  ls_fbilhdr_dtl-amount
                         afterd_net_amount      =  ls_fbilhdr_dtl-afterd_net_amount
                         annex_gross_amount     =  ls_fbilhdr_dtl-annex_gross_amount
                         annex_service_charge   =  ls_fbilhdr_dtl-annex_service_charge
                         annex_znet_amt         =  ls_fbilhdr_dtl-annex_znet_amt
                         inadd_items            =  ls_fbilhdr_dtl-inadd_items
                         non_sec_amt            =  ls_fbilhdr_dtl-non_sec_amt
                         co_payment_amt         =  ls_fbilhdr_dtl-co_payment_amt
                         approved               =  ls_fbilhdr_dtl-approved
                         gstin_no               =  ls_fbilhdr_dtl-gstin_no
                         cuky                   =  ls_fbilhdr_dtl-cuky
                      %control = VALUE #(
                      either                    =  if_abap_behv=>mk-on
                      ipd_bill                  =  if_abap_behv=>mk-on
                      patname                   =  if_abap_behv=>mk-on
                      zdate                     =  if_abap_behv=>mk-on
                      ztime                     =  if_abap_behv=>mk-on
                      status                    =  if_abap_behv=>mk-on
                      tparefno                  =  if_abap_behv=>mk-on
                      statcount                 =  if_abap_behv=>mk-on
                      secamt                    =  if_abap_behv=>mk-on
                      gross_amount              =  if_abap_behv=>mk-on
                      befr_gross_amount         =  if_abap_behv=>mk-on
                      package_amount            =  if_abap_behv=>mk-on
                      excess_amount             =  if_abap_behv=>mk-on
                      service_charge            =  if_abap_behv=>mk-on
                      disc_per                  =  if_abap_behv=>mk-on
                      zdisc_amt                 =  if_abap_behv=>mk-on
                      znet_amt                  =  if_abap_behv=>mk-on
                      amount                    =  if_abap_behv=>mk-on
                      afterd_net_amount         =  if_abap_behv=>mk-on
                      annex_gross_amount        =  if_abap_behv=>mk-on
                      annex_service_charge      =  if_abap_behv=>mk-on
                      annex_znet_amt            =  if_abap_behv=>mk-on
                      inadd_items               =  if_abap_behv=>mk-on
                      non_sec_amt               =  if_abap_behv=>mk-on
                      co_payment_amt            =  if_abap_behv=>mk-on
                      approved                  =  if_abap_behv=>mk-on
                      gstin_no                  =  if_abap_behv=>mk-on
                      cuky                      =  if_abap_behv=>mk-on


                ) ) ) .

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_delitem.
    SELECT adm_id AS adm_id, patient_id AS patient_id, itemno AS itemno FROM zpost_del_it_dt
      FOR ALL ENTRIES IN @entities
      WHERE patient_id = @entities-patient_id
      AND adm_id = @entities-adm_id
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zpost_del_item-itemno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patient_id = @ls_final_key-patient_id
      AND adm_id = @ls_final_key-adm_id
       INTO @DATA(lv_itemno_dt).

      SELECT MAX( itemno ) FROM zpost_del_item
            WHERE patient_id = @ls_final_key-patient_id
      AND adm_id = @ls_final_key-adm_id
            INTO @DATA(lv_itemno_db).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).
        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-patient_id = ls_final_key-patient_id.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key )
                        TO mapped-zhims_i_ipd_postbill_del_item.

      ENDLOOP.
      CLEAR : lv_itemno_db.

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_doc.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(lv_date).
    SELECT adm_id AS adm_id, patient_id AS patient_id, itemno AS itemno FROM zipd_doc_item_dt
        FOR ALL ENTRIES IN @entities
        WHERE patient_id = @entities-patient_id
        AND adm_id = @entities-adm_id
        INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zpost_del_item-itemno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patient_id = @ls_final_key-patient_id
      AND adm_id = @ls_final_key-adm_id
       INTO @DATA(lv_itemno_dt).

      SELECT MAX( itemno ) FROM zipd_doc_item
            WHERE patient_id = @ls_final_key-patient_id
            AND adm_id = @ls_final_key-adm_id
            INTO @DATA(lv_itemno_db).

      SELECT SINGLE vdate FROM zipd_doctor
                  WHERE patient_id = @ls_final_key-patient_id
                  AND adm_id = @ls_final_key-adm_id
                  INTO @DATA(lv_vdate_hd).
      IF lv_vdate_hd IS INITIAL.
        lv_vdate_hd = lv_date.
      ENDIF.

      LOOP AT ls_final_key-%target INTO DATA(ls_item).
        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        lv_itemno += 1.
        ls_item-itemno = lv_itemno.
        ls_item-patient_id = ls_final_key-patient_id.
        ls_item-vdate = lv_vdate_hd.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key )
                        TO mapped-zhims_i_ipd_postbill_doc.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDPOBILL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    SELECT FROM yvh_ipd_rcpt_paytype FIELDS value_position, text  INTO TABLE @DATA(lt_payment_type).
    SORT: lt_payment_type BY value_position.
    DATA(lv_adv)    =  lt_payment_type[ 1 ]-text .
    DATA(lv_final)  =  lt_payment_type[ 2 ]-text .
    DATA(lv_befadv) =  lt_payment_type[ 3 ]-text .

    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_postbill_hd ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_pobill).
    LOOP AT lt_pobill INTO DATA(ls_pobill).
      SELECT SINGLE * FROM zyipd_postbil_hd WHERE patient_id  = @ls_pobill-patient_id
            AND adm_id = @ls_pobill-adm_id
            INTO @DATA(pobilldb).

      APPEND VALUE #(

        %tky = ls_pobill-%tky


        %action-edit  = COND #( WHEN ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDPOBILL'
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
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD earlynumbering_cba_sprhd.
    SELECT SINGLE FROM zipd_spr FIELDS MAX( sprno )  INTO @DATA(id_max).
    SELECT SINGLE FROM zipd_sprhd_dt FIELDS MAX( sprno )  INTO @DATA(id_max1).


    LOOP AT entities INTO DATA(entity).
      LOOP AT entity-%target INTO DATA(ls_item).
        IF id_max IS INITIAL AND id_max1 IS INITIAL.
          id_max = c_min_spr.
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
            """change on 13.05.25
            ls_item-sprno = id_max.
            APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key )
              TO mapped-zhims_i_ipd_postbill_spr_hd.
          ELSE.
            CLEAR id_max.
            SELECT MAX( sprno ) FROM zipd_spr INTO @id_max.
            id_max += 1.
            TRY.
                DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_postbill_spr_hd.
                DATA failed_patient LIKE LINE OF failed-zhims_i_ipd_postbill_spr_hd.
                "Instantiate lock object
                DATA(lock) = cl_abap_lock_object_factory=>get_instance( iv_name = 'EZSPR_IPD' ).

              CATCH cx_abap_lock_failure INTO DATA(exception).

            ENDTRY.
            CLEAR id_max.
            SELECT MAX( sprno ) FROM zipd_spr INTO @id_max.
            id_max += 1.
            ls_item-sprno = id_max.
            TRY.
                lock->enqueue(
                    it_parameter  = VALUE #( (  name = 'sprno' value = REF #( ls_item-sprno ) ) )
                ).
                ls_item-sprno = id_max.
                APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_ipd_postbill_spr_hd.
              CATCH cx_abap_foreign_lock cx_abap_lock_failure.
                "handle exception
            ENDTRY.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    CLEAR: id_max.
  ENDMETHOD.

  METHOD precheck_cba_sprhd.
    READ ENTITIES OF zhims_i_ipd_postbill_hd IN LOCAL MODE
           ENTITY zhims_i_ipd_postbill_hd
           FIELDS ( adm_id )
           WITH CORRESPONDING #( entities )
           RESULT DATA(lt_headers).

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_parent_entity>).
      READ TABLE lt_headers INDEX 1 INTO DATA(ls_header_db).
      SELECT SINGLE zeffectdt
        FROM zipd_discharge
        WHERE zadmissionid = @ls_header_db-adm_id
        INTO @DATA(lv_discharge_date).

      IF lv_discharge_date IS NOT INITIAL.

        LOOP AT <ls_parent_entity>-%target ASSIGNING FIELD-SYMBOL(<ls_new_spr>).

          IF <ls_new_spr>-zdate > lv_discharge_date.

            APPEND VALUE #(
              %tky = <ls_parent_entity>-%tky  " The Parent Key
              %cid = <ls_new_spr>-%cid    " The Content ID of the specific new child line
            ) TO failed-zhims_i_ipd_postbill_hd.

            APPEND VALUE #(
              %tky = <ls_parent_entity>-%tky
              %cid = <ls_new_spr>-%cid
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = |Surgery cannot be after Discharge{ lv_discharge_date DATE = USER }.|
                     )
            ) TO reported-zhims_i_ipd_postbill_hd.

          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
