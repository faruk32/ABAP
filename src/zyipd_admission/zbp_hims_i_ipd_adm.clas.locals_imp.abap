CLASS lsc_zhims_i_ipd_adm DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.


ENDCLASS.

CLASS lsc_zhims_i_ipd_adm IMPLEMENTATION.

  METHOD save_modified.
    DATA : lt_patbill TYPE STANDARD TABLE OF zipd_fbill_hdr.
    DATA : lt_patbillhead TYPE STANDARD TABLE OF zbill_head_item.
    DATA : ls_patbillhead TYPE  zbill_head_item.
    DATA : lt_pobill TYPE STANDARD TABLE OF zipd_postingbill.
    DATA : lt_pobillhead TYPE STANDARD TABLE OF zipd_pobill_head.
    DATA : ls_pobillhead TYPE  zipd_pobill_head.
    DATA : lt_admission TYPE TABLE OF zipd_adm.
    DATA : lv_crtupd_flag TYPE c LENGTH 3 VALUE 'CRT'.
    DATA : ls_adm_new TYPE zipd_adm.
*****************************For Gst*****************************************
    DATA : gst_bedid   TYPE zbed_id,
           gst_payer   TYPE zpayer,
           gst_payerid TYPE zadm_id,
           lv_bedrate  TYPE zamount.
    DATA(obj_gst) = NEW zcl_bed_gst_handler(  ).
**********************************************************************
***********************************CHANGES FOR CANTEEN.done By Anannya Halder 25.08.2025 **********************************************
    DATA: ls_crt_canteen TYPE zcanteen.
    IF create-zhims_i_ipd_adm IS NOT INITIAL.
      LOOP AT create-zhims_i_ipd_adm INTO DATA(ls_crt).
        ls_crt_canteen-admid = ls_crt-adm_id.
        ls_crt_canteen-patientid = ls_crt-patient_id.
        ls_crt_canteen-patientname = ls_crt-full_name .
        ls_crt_canteen-food = ls_crt-food.
        ls_crt_canteen-admdate = ls_crt-eff_date.
        ls_crt_canteen-bedid = ls_crt-alloc_bed.
        SELECT SINGLE ward_desc FROM zbed_master_dtld WHERE bedid = @ls_crt-alloc_bed INTO @DATA(lv_bedward).
        ls_crt_canteen-ward = lv_bedward.
        IF ls_crt-food = 'VEGETERIAN'.
          ls_crt_canteen-rate = 290.
        ELSEIF ls_crt-food = 'NON VEGETERIAN'.
          ls_crt_canteen-rate = 300.
        ENDIF.
        "FOR LOG DETAILS
        ls_crt_canteen-zcreatedby = ls_crt-zcreatedby.
        ls_crt_canteen-zcreatedat = ls_crt-zcreatedat.
        ls_crt_canteen-zchangedby = ls_crt-zchngdby.
        ls_crt_canteen-zlastchanged = ls_crt-zlastchanged.
        ls_crt_canteen-zlcllastchanged = ls_crt-zlcllastchanged.

        MODIFY zcanteen FROM @ls_crt_canteen.
        CLEAR : ls_crt_canteen.
      ENDLOOP.
    ENDIF.
    IF update-zhims_i_ipd_adm IS NOT INITIAL.
      DATA: ls_new_canteen TYPE zcanteen.
      LOOP AT update-zhims_i_ipd_adm INTO DATA(ls_upd).
        SELECT SINGLE * FROM zcanteen WHERE patientid = @ls_upd-patient_id
        AND admid = @ls_upd-adm_id INTO @DATA(ls_old_canteen).
        ls_new_canteen-admid = ls_old_canteen-admid.
        ls_new_canteen-patientid = ls_old_canteen-patientid.
        ls_new_canteen-patientname = ls_old_canteen-patientname .
        ls_new_canteen-zcreatedby = ls_old_canteen-zcreatedby.
        ls_new_canteen-zcreatedat = ls_old_canteen-zcreatedat.
        ls_new_canteen-admdate = ls_crt-eff_date.
        ls_new_canteen-bedid = ls_crt-alloc_bed.
        IF ls_upd-food IS NOT INITIAL.
          ls_new_canteen-food = ls_upd-food.
          IF ls_upd-food = 'VEGETERIAN'.
            ls_new_canteen-rate = 290.
          ELSEIF ls_upd-food = 'NON VEGETERIAN'.
            ls_new_canteen-rate = 300.
          ENDIF.
        ELSE.
          ls_new_canteen-food = ls_old_canteen-food.
          ls_new_canteen-rate = ls_old_canteen-rate.
        ENDIF.
        IF ls_upd-alloc_bed IS NOT INITIAL.
          SELECT SINGLE ward_desc FROM zbed_master_dtld WHERE bedid = @ls_upd-alloc_bed INTO @lv_bedward.
          ls_new_canteen-bedid = ls_upd-alloc_bed.
          ls_new_canteen-ward = lv_bedward.
        ELSE.
          ls_new_canteen-bedid = ls_old_canteen-bedid.
          ls_new_canteen-ward  = ls_old_canteen-ward .
        ENDIF.
        IF ls_upd-eff_date IS NOT INITIAL.
          ls_new_canteen-admdate = ls_upd-eff_date.
        ELSE.
          ls_new_canteen-admdate = ls_old_canteen-admdate.

        ENDIF.
        ls_new_canteen-zchangedby = ls_upd-zchngdby.
        ls_new_canteen-zlastchanged = ls_upd-zlastchanged.

        MODIFY zcanteen FROM @ls_new_canteen.
        CLEAR ls_new_canteen.
      ENDLOOP.

    ENDIF.
***********************************************************************************************************************************
    IF create-zhims_i_ipd_adm IS NOT INITIAL.
      lt_admission = CORRESPONDING #( create-zhims_i_ipd_adm ).
      lt_patbill = CORRESPONDING #( create-zhims_i_ipd_adm ).
      lt_pobill = CORRESPONDING #( create-zhims_i_ipd_adm ).
      lv_crtupd_flag = 'CRT'.
    ENDIF.

    IF  lt_admission IS NOT INITIAL.

      DATA(ls_admission) = lt_admission[ 1 ].
      DATA ls_ratestruct TYPE zbed_master.
***********************************GST calculation.done By Anannya Halder 17.04.2025 **********************************************
      gst_bedid    = ls_admission-alloc_bed.
      gst_payer    = ls_admission-payer.
      gst_payerid  = ls_admission-payerid.
      TRY.
          DATA(bed_gst_amount) = obj_gst->gst_handler_admission( bedid = gst_bedid
                                                                      payer = gst_payer
                                                                      payerid = gst_payerid ).
        CATCH cx_static_check.
      ENDTRY.
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @ls_admission-patient_id INTO @DATA(lv_loc).

      IF ls_admission-payerid  IS NOT INITIAL.
        SELECT SINGLE * FROM zbed_master
        WHERE bedid = @ls_admission-alloc_bed
        AND ratetype = @ls_admission-chgbl_rate_typ
        AND payer = @ls_admission-payer
        AND uhid = @ls_admission-payerid
        AND validfo <= @ls_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
        AND validto >= @ls_admission-eff_date
        AND location = @lv_loc                              "Add Location for Siliguri on 15.10.25
        INTO @ls_ratestruct.
      ENDIF.
      IF ls_ratestruct IS INITIAL.
        SELECT SINGLE * FROM zbed_master
          WHERE bedid = @ls_admission-alloc_bed
          AND ratetype = @ls_admission-chgbl_rate_typ
          AND payer = @ls_admission-payer
          AND uhid IS INITIAL
          AND validfo <= @ls_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_admission-eff_date
          AND location = @lv_loc                              "Add Location for Siliguri on 15.10.25
          INTO @ls_ratestruct.
      ENDIF.
*      IF ls_admission-payerid  IS NOT INITIAL.
      IF ls_ratestruct IS INITIAL.
        SELECT SINGLE * FROM zbed_master
        WHERE ratetype = @ls_admission-chgbl_rate_typ
*        AND bedid = @ls_admission-alloc_bed
        AND payer = @ls_admission-payer
        AND uhid = @ls_admission-payerid
        AND validfo <= @ls_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
        AND validto >= @ls_admission-eff_date
        AND location = @lv_loc                              "Add Location for Siliguri on 15.10.25
        INTO @ls_ratestruct.
      ENDIF.
      IF ls_ratestruct IS INITIAL.
        SELECT SINGLE * FROM zbed_master
          WHERE ratetype = @ls_admission-chgbl_rate_typ
*          AND bedid = @ls_admission-alloc_bed
          AND payer = @ls_admission-payer
          AND uhid IS INITIAL
          AND validfo <= @ls_admission-eff_date               "Changed by Sudipta for rate struc date range on 02.09.25
          AND validto >= @ls_admission-eff_date
          AND location = @lv_loc                              "Add Location for Siliguri on 15.10.25
          INTO @ls_ratestruct.
      ENDIF.
*      IF bed_gst_amount IS NOT INITIAL.
*        lv_bedrate = ls_ratestruct-rate + bed_gst_amount.
*      ELSE.
      lv_bedrate = ls_ratestruct-rate.
*      ENDIF.

      SELECT SINGLE bed_type FROM zbed_master_dtld
      WHERE bedid = @ls_admission-alloc_bed
      AND location = @lv_loc                               "Patient Location on 15.01.26
      INTO @DATA(lv_bed_type).

*******************************************************************************************************

      LOOP AT lt_patbill ASSIGNING FIELD-SYMBOL(<ls_patbill>).
        SELECT SINGLE * FROM zipd_fbill_hdr
        WHERE ipd_bill = ( SELECT MAX( ipd_bill ) FROM zipd_fbill_hdr )
        INTO @DATA(ls_bill).
        IF ls_bill IS INITIAL.
          ls_bill-ipd_bill = 'IP5000000'.
        ENDIF.
        DATA(lv_ipd_bill) = ls_bill-ipd_bill.
        IF create-zhims_i_ipd_adm IS NOT INITIAL.
          DATA(pref_ipd_bill) = ls_bill-ipd_bill+0(2).
          DATA(num_ipd_bill) = CONV i( ls_bill-ipd_bill+2(7) ) + 1.
          lv_ipd_bill = |{ pref_ipd_bill }{ num_ipd_bill }|.
        ENDIF.
        <ls_patbill>-ipd_bill   = lv_ipd_bill.

        <ls_patbill>-zdate      = cl_abap_context_info=>get_system_date( ).
        TRY.
            DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
        <ls_patbill>-ztime      = systime_local.
        <ls_patbill>-gross_amount      = lv_bedrate.
        <ls_patbill>-befr_gross_amount      = lv_bedrate.
        <ls_patbill>-znet_amt          = lv_bedrate.
        <ls_patbill>-cuky      = ls_bill-cuky.
        <ls_patbill>-status      = 'PROVISIONAL'.
        <ls_patbill>-patname  = ls_admission-full_name.
        <ls_patbill>-zcreatedby = cl_abap_context_info=>get_user_technical_name(  ).
        <ls_patbill>-zchngdby   = cl_abap_context_info=>get_user_technical_name(  ).
      ENDLOOP.
      LOOP AT lt_pobill ASSIGNING FIELD-SYMBOL(<ls_pobill>).
        SELECT SINGLE * FROM zipd_postingbill
        WHERE ipd_bill = ( SELECT MAX( ipd_bill ) FROM zipd_postingbill )
        INTO @DATA(ls_pobill).
        IF ls_pobill IS INITIAL.
          ls_pobill-ipd_bill = 'IP5000000'.
        ENDIF.
        DATA(lv_ipd_pobill) = ls_pobill-ipd_bill.
        IF create-zhims_i_ipd_adm IS NOT INITIAL.
          DATA(pref_ipd_pobill) = ls_pobill-ipd_bill+0(2).
          DATA(num_ipd_pobill) = CONV i( ls_pobill-ipd_bill+2(7) ) + 1.
          lv_ipd_pobill = |{ pref_ipd_bill }{ num_ipd_bill }|.
        ENDIF.
        <ls_pobill>-ipd_bill   = lv_ipd_pobill.
        <ls_pobill>-zdate      = cl_abap_context_info=>get_system_date( ).
        TRY.
            DATA(time_zonepo) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systimepo).
        CONVERT TIME STAMP systimepo TIME ZONE time_zonepo INTO TIME DATA(systimepo_local).
        <ls_pobill>-ztime      = systimepo_local.
        <ls_pobill>-cuky      = ls_pobill-cuky.
        <ls_pobill>-gross_amount      = lv_bedrate.
        <ls_pobill>-befr_gross_amount      = lv_bedrate.
        <ls_pobill>-patname  = ls_admission-full_name.
*        <ls_pobill>-znet_amt          = lv_bedrate.
        <ls_pobill>-zcreatedby = cl_abap_context_info=>get_user_technical_name(  ).
        <ls_pobill>-zchngdby   = cl_abap_context_info=>get_user_technical_name(  ).
      ENDLOOP.
      " Bill Head Item Patient """""""""""""""""""""""""""""""

      ls_patbillhead-itm_no = 1.
      ls_patbillhead-ipd_bill = lv_ipd_bill.
      ls_patbillhead-patient_id = ls_admission-patient_id.
      ls_patbillhead-bill_head = 'BED CHARGES'.
      ls_patbillhead-bill_subhead = 'BED CHARGES'.
      ls_patbillhead-cuky = 'INR'.

      IF ls_ratestruct IS NOT INITIAL.
        ls_patbillhead-amount     = lv_bedrate * ( ls_admission-adm_date - ls_admission-eff_date ).
        ls_patbillhead-net_amount = lv_bedrate  * ( ls_admission-adm_date - ls_admission-eff_date ).
      ENDIF.
      "create billhead patient / posting bill
      APPEND ls_patbillhead TO lt_patbillhead.
      MODIFY zbill_head_item FROM TABLE @lt_patbillhead.
      " Bill Head Item Post """""""""""""""""""""""""""""""

      ls_pobillhead-itm_no = 1.
      ls_pobillhead-ipd_bill = lv_ipd_bill.
      ls_pobillhead-patient_id = ls_admission-patient_id.
      ls_pobillhead-ipd_bill = ls_patbillhead-ipd_bill.
      ls_pobillhead-bill_head = 'BED CHARGES'.
      ls_pobillhead-bill_subhead = 'BED CHARGES'.
      ls_pobillhead-cuky = 'INR'.

      IF ls_ratestruct IS NOT INITIAL.
        ls_pobillhead-amount = lv_bedrate.
        ls_pobillhead-net_amount = lv_bedrate * ( ls_admission-adm_date - ls_admission-eff_date ).
      ENDIF.

      APPEND ls_pobillhead TO lt_pobillhead.

*      IF lv_crtupd_flag = 'CRT' OR lv_crtupd_flag IS INITIAL.
      MODIFY zipd_pobill_head FROM TABLE @lt_pobillhead.
      MODIFY zipd_fbill_hdr FROM TABLE @lt_patbill .
      MODIFY zipd_postingbill FROM TABLE @lt_pobill .
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " Adding One line to ZPATBH_BED Table
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      DATA: lt_zpatbh_bed TYPE TABLE OF zpatbh_bed,
            ls_zpatbh_bed TYPE zpatbh_bed.
      ls_zpatbh_bed-itmno         = 1.
      ls_zpatbh_bed-ipdbill       = lv_ipd_bill.
      ls_zpatbh_bed-patientid     = ls_admission-patient_id.
      ls_zpatbh_bed-admid         = ls_admission-adm_id.
      ls_zpatbh_bed-ipdbill       = ls_patbillhead-ipd_bill.
      ls_zpatbh_bed-admissiondate = ls_admission-eff_date.
      ls_zpatbh_bed-currentdate   = ls_admission-adm_date.
      ls_zpatbh_bed-billhead      = 'BED CHARGES'.
      ls_zpatbh_bed-subbillhead   = 'BED CHARGES'..
      ls_zpatbh_bed-cukyfield     = 'INR'.
      ls_zpatbh_bed-matnr         = ls_admission-alloc_bed.
      ls_zpatbh_bed-noofdays      = ls_admission-adm_date - ls_admission-eff_date.
      IF ls_zpatbh_bed-noofdays IS INITIAL.
        ls_zpatbh_bed-noofdays = 1.
      ENDIF.
      ls_zpatbh_bed-matdesc       = ls_admission-chgbl_bed_typ.
      ls_zpatbh_bed-rate          = lv_bedrate.
      ls_zpatbh_bed-amount        = lv_bedrate * ls_zpatbh_bed-noofdays.
      ls_zpatbh_bed-cukyfield     = 'INR'.

      APPEND ls_zpatbh_bed TO lt_zpatbh_bed.
      CLEAR: ls_zpatbh_bed.
      MODIFY zpatbh_bed FROM TABLE @lt_zpatbh_bed .

      DATA: lt_zpobh_bed TYPE TABLE OF zpobh_bed,
            ls_zpobh_bed TYPE zpobh_bed.
      ls_zpobh_bed-itmno = 1.
      ls_zpobh_bed-ipdbill = lv_ipd_bill.
      ls_zpobh_bed-patientid = ls_admission-patient_id.
      ls_zpobh_bed-admid = ls_admission-adm_id.
*        ls_zpobh_bed-ipdbill = ls_patbillhead-ipd_bill.
      ls_zpobh_bed-admissiondate = ls_admission-eff_date.
      ls_zpobh_bed-currentdate = ls_admission-adm_date.
      ls_zpobh_bed-billhead = 'BED CHARGES'.
      ls_zpobh_bed-subbillhead = 'BED CHARGES'.
      ls_zpobh_bed-cukyfield = 'INR'.
      ls_zpobh_bed-matnr = ls_admission-alloc_bed.
      ls_zpobh_bed-noofdays = ls_admission-adm_date - ls_admission-eff_date.
      IF ls_zpobh_bed-noofdays IS INITIAL.
        ls_zpobh_bed-noofdays = 1.
      ENDIF.
      ls_zpobh_bed-matdesc = ls_admission-chgbl_bed_typ.
      ls_zpobh_bed-rate = lv_bedrate.
      ls_zpobh_bed-amount = lv_bedrate * ls_zpobh_bed-noofdays.
      ls_zpobh_bed-cukyfield = 'INR'.
      APPEND ls_zpobh_bed TO lt_zpobh_bed.
      CLEAR: ls_zpobh_bed.
      MODIFY zpobh_bed FROM TABLE @lt_zpobh_bed .
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " BED Creation
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      DATA: lt_ipd_bed TYPE TABLE OF zipd_bed_item,
            ls_ipd_bed TYPE zipd_bed_item.
      DATA: lt_ipd_bed_hdr TYPE TABLE OF zipd_bed,
            ls_ipd_bed_hdr TYPE zipd_bed.

*      data: lv_rate_type TYPE zipd_bed-rate_typ.
*      lv_rate_type = to_upper( ls_admission-chgbl_rate_typ ).

      """""""""""""""""""""""" Bed Item """"""""""""""""""""""""""""""""""""""""""""""""
      ls_ipd_bed-sl_no        = '3301'.
*      ls_ipd_bed-sl_no        = lv_ipd_bill.
      ls_ipd_bed-patient_id   = ls_admission-patient_id.
      ls_ipd_bed-adm_id       = ls_admission-adm_id.

      ls_ipd_bed-presentbed   = ls_admission-chgbl_bed_typ.
*      ls_ipd_bed-presentbed   = lv_bed_type.
      ls_ipd_bed-presentbedid = ls_admission-alloc_bed.
*      ls_ipd_bed-pre_rate_typ = ls_admission-chgbl_rate_typ.
      ls_ipd_bed-pre_rate_typ = to_upper( ls_admission-chgbl_rate_typ ).
      ls_ipd_bed-changablebedid = ls_admission-alloc_bed.
      ls_ipd_bed-changablebed = ls_admission-chgbl_bed_typ.
*      ls_ipd_bed-changablebed = lv_bed_type.
      ls_ipd_bed-chgbl_rate_typ = to_upper( ls_admission-chgbl_rate_typ ).

      ls_ipd_bed-fromdt       = ls_admission-eff_date.
*      ls_ipd_bed-todt         = ls_admission-eff_date. " commenting  here
      ls_ipd_bed-todt         = ls_admission-adm_date.
      ls_ipd_bed-noofdays     = ls_admission-adm_date  - ls_admission-eff_date.
      IF ls_ipd_bed-noofdays IS INITIAL.
        ls_ipd_bed-noofdays = 1.
      ENDIF.
      ls_ipd_bed-eff_time     = ls_admission-eff_time.
      ls_ipd_bed-charge       = lv_bedrate.
      ls_ipd_bed-cuky_field   = 'INR'.
      ls_ipd_bed-rate         =  lv_bedrate * ls_ipd_bed-noofdays.

      APPEND ls_ipd_bed TO lt_ipd_bed.
      DELETE lt_ipd_bed WHERE charge IS INITIAL.

      MODIFY zipd_bed_item FROM TABLE @lt_ipd_bed .

      """""""""""""""""""""""" Bed Header """"""""""""""""""""""""""""""""""""""""""""""""
*      ls_ipd_bed_hdr-adm_id = ls_admission-adm_id.
*      ls_ipd_bed_hdr-patient_id = ls_admission-patient_id.
      ls_ipd_bed_hdr-adm_id     = ls_admission-adm_id.
      ls_ipd_bed_hdr-patient_id = ls_admission-patient_id.
      ls_ipd_bed_hdr-bed_id     = ls_admission-alloc_bed.
      ls_ipd_bed_hdr-rate_typ   = to_upper( ls_admission-chgbl_rate_typ ).
      ls_ipd_bed_hdr-bed_type   = ls_admission-chgbl_bed_typ.
*      ls_ipd_bed_hdr-bed_type   = lv_bed_type.
      ls_ipd_bed_hdr-eff_date   = ls_admission-eff_date.
      ls_ipd_bed_hdr-eff_time   = ls_admission-eff_time.


      ls_ipd_bed_hdr-bednetamount = ls_ipd_bed-rate.

      APPEND ls_ipd_bed_hdr TO lt_ipd_bed_hdr.
      CLEAR: ls_ipd_bed_hdr, ls_ipd_bed.
      MODIFY zipd_bed FROM TABLE @lt_ipd_bed_hdr .

      """"""""""""""""""""""""""""" Update Adm_id in IPD Receipt"""""""""""""""""""""""""""""""""""""""""
*      DATA: lt_ipd_rcpt TYPE TABLE OF zipd_rcpt_hd,
*            ls_ipd_rcpt TYPE zipd_rcpt_hd.
*      DATA: lt_ipd_rcpt_item TYPE TABLE OF zipd_rcpt_item,
*            ls_ipd_rcpt_item TYPE zipd_rcpt_item.
*
      SELECT SINGLE  * FROM zipd_rcpt_hd
      WHERE patientid = @ls_admission-patient_id
      AND admissionno IS INITIAL
      INTO @DATA(ls_ipd_rcpt).
*
*      IF ls_ipd_rcpt-patientid = ls_admission-patient_id AND ls_ipd_rcpt-admissionno IS INITIAL.
      ls_ipd_rcpt-admissionno = ls_admission-adm_id.
*
*      ENDIF.
*      APPEND ls_ipd_rcpt to lt_ipd_rcpt.
*      clear: ls_ipd_rcpt.
      MODIFY  zipd_rcpt_hd FROM @ls_ipd_rcpt.

      SELECT SINGLE  * FROM zipd_rcpt_item
      WHERE patientid = @ls_admission-patient_id
      AND admissionno IS INITIAL
      INTO @DATA(ls_ipd_rcpt_item).

      ls_ipd_rcpt_item-admissionno = ls_admission-adm_id.
      MODIFY  zipd_rcpt_item FROM @ls_ipd_rcpt_item.

      SELECT SINGLE  * FROM zipd_rfnd
      WHERE zpatient_id = @ls_admission-patient_id
      AND adm_id IS INITIAL
      INTO @DATA(ls_ipd_rfnd).

      ls_ipd_rfnd-adm_id = ls_admission-adm_id.
      MODIFY  zipd_rfnd FROM @ls_ipd_rfnd.

      """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Update Scenario
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    CLEAR: lt_patbill ,
     lt_patbillhead ,
     ls_patbillhead ,
     lt_pobill ,
     lt_pobillhead ,
     ls_pobillhead ,
     lt_admission .
    TRY.
        time_zone = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD systime.
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sysdate_local).
    IF update-zhims_i_ipd_adm IS NOT INITIAL.
      lt_admission = CORRESPONDING #( update-zhims_i_ipd_adm ).
      lt_patbill = CORRESPONDING #( update-zhims_i_ipd_adm ).
      lt_pobill = CORRESPONDING #( update-zhims_i_ipd_adm ).
      lv_crtupd_flag = 'UPD'.
      DATA(o_adjustrate) = NEW zcl_adjustpayer_rate( ).
      IF lt_admission IS NOT INITIAL.
        DATA(lv_admid) = lt_admission[ 1 ]-adm_id.
        DATA(lv_currentdate) = lt_admission[ 1 ]-eff_date.
        DATA(lv_current_efftime) = lt_admission[ 1 ]-eff_time.        "changed on 15.01.26
        DATA(lv_patientid) = lt_admission[ 1 ]-patient_id.
        DATA(lv_payeruhid) = lt_admission[ 1 ]-payerid.
        DATA(lv_payercat)  = lt_admission[ 1 ]-payer.
        DATA(lv_bedid)     = lt_admission[ 1 ]-alloc_bed.
        DATA(lv_ratetyp)   = lt_admission[ 1 ]-chgbl_rate_typ.
        DATA(lv_name)     = lt_admission[ 1 ]-full_name.
        SELECT SINGLE * FROM zipd_fbill_hdr
        WHERE adm_id = @lv_admid
        INTO @DATA(ls_patbilldet).
        SELECT SINGLE * FROM zipd_postingbill
        WHERE adm_id = @lv_admid
        INTO @DATA(ls_pobilldet).
        IF lv_name IS NOT INITIAL.
          ls_patbilldet-patname = lv_name.
          ls_pobilldet-patname = lv_name.
          MODIFY zipd_fbill_hdr FROM @ls_patbilldet.
          MODIFY zipd_postingbill FROM @ls_pobilldet.
        ENDIF.
        SELECT SINGLE * FROM zipd_adm
        WHERE patient_id = @lv_patientid
        AND adm_id = @lv_admid
        INTO @DATA(ls_admission_new).
        IF lv_currentdate IS INITIAL.
          lv_currentdate = ls_admission_new-eff_date.
        ELSE.
          ls_admission_new-eff_date = lv_currentdate .
        ENDIF.
*        if lv_bedid is INITIAL.
*        lv_bedid = ls_admission_new-alloc_bed.
*        ENDIF.

        IF lv_currentdate IS NOT INITIAL.

*          IF lv_payeruhid IS INITIAL.
*            lv_payeruhid = ls_admission_new-payerid.
*          ENDIF.
****************************comment by sudipta 30.07.25**************************************************************
*          IF lv_bedid IS NOT INITIAL AND lv_payercat IS INITIAL. " when Bed id changed but payer is not chaged
*            lv_payercat = ls_admission_new-payer.
*            lv_payeruhid = ls_admission_new-payerid.
*
*          ELSEIF lv_bedid IS INITIAL AND lv_payercat IS NOT INITIAL.
*            lv_bedid =  ls_admission_new-alloc_bed.
*          ENDIF.

          IF lv_bedid IS NOT INITIAL.                       "changed by sudipta on 30.07.25
            lv_payercat = ls_admission_new-payer.
            lv_payeruhid = ls_admission_new-payerid.
            lv_ratetyp = ls_admission_new-chgbl_rate_typ.
          ENDIF.

          IF lv_ratetyp IS NOT INITIAL.
            lv_bedid =  ls_admission_new-alloc_bed.
            lv_payercat = ls_admission_new-payer.
            lv_payeruhid = ls_admission_new-payerid.
          ENDIF.

          IF lv_payercat IS NOT INITIAL.
            lv_bedid =  ls_admission_new-alloc_bed.
            lv_ratetyp = ls_admission_new-chgbl_rate_typ.
          ENDIF.

          IF lv_bedid IS INITIAL.
            lv_bedid = ls_admission_new-alloc_bed.
          ENDIF.
          IF lv_ratetyp IS INITIAL.
            lv_ratetyp = ls_admission_new-chgbl_rate_typ.
          ENDIF.
          IF lv_payercat IS INITIAL.
            lv_payercat = ls_admission_new-payer.
            lv_payeruhid = ls_admission_new-payerid.
          ENDIF.
        ENDIF.
        IF lv_bedid IS NOT INITIAL AND lv_payercat IS NOT INITIAL AND lv_ratetyp IS NOT INITIAL.
          ls_admission_new-payer = lv_payercat.
          ls_admission_new-payerid = lv_payeruhid.
          ls_admission_new-alloc_bed = lv_bedid.
          ls_admission_new-chgbl_rate_typ = lv_ratetyp.
        ENDIF.
*        IF lv_bedid IS INITIAL.
*          SELECT SINGLE alloc_bed FROM  zipd_adm
*          WHERE patient_id = @lv_patientid
*          AND adm_id = @lv_admid
*          INTO @lv_bedid.
*        ENDIF.
*      Bed Adjust based on effective date
        IF lv_currentdate IS NOT INITIAL OR lv_current_efftime  IS NOT INITIAL.   "Change on 15.01.26
          SELECT SINGLE * FROM zipd_bed
          WHERE adm_id = @ls_admission_new-adm_id
          AND patient_id = @ls_admission_new-patient_id
          INTO @DATA(ls_bed_hdr).

          SELECT * FROM zipd_bed_item
          WHERE adm_id = @ls_admission_new-adm_id
          AND patient_id = @ls_admission_new-patient_id
          INTO TABLE @DATA(lt_bed_item).

          DATA(lt_bed_item_del) = lt_bed_item.
          SORT lt_bed_item BY sl_no ASCENDING.
          SELECT MIN( sl_no ) FROM zipd_bed_item
          WHERE adm_id = @ls_admission_new-adm_id
          AND sl_no <> '3301'
          INTO @DATA(lv_first_bed_transfer).
          SELECT MAX( sl_no ) FROM zipd_bed_item
          WHERE adm_id = @ls_admission_new-adm_id
          AND sl_no <> '3301'
          INTO @DATA(lv_last_bed_transfer).
          DATA lv_netamount TYPE zamount.
          LOOP AT lt_bed_item ASSIGNING FIELD-SYMBOL(<fs_bed_item>) .
            IF <fs_bed_item>-sl_no = '3301'.
              <fs_bed_item>-fromdt = lv_currentdate.
*              <fs_bed_item>-todt = sysdate_local.
              <fs_bed_item>-todt = lv_currentdate.
              <fs_bed_item>-eff_time = lv_current_efftime.         "Change on 15.01.26
              <fs_bed_item>-noofdays = <fs_bed_item>-todt - <fs_bed_item>-fromdt.
              <fs_bed_item>-rate   = <fs_bed_item>-charge * <fs_bed_item>-noofdays.
              lv_netamount = 0.
            ELSE.
              IF lv_first_bed_transfer IS NOT INITIAL.
                IF <fs_bed_item>-sl_no = lv_first_bed_transfer.
                  <fs_bed_item>-fromdt = lv_currentdate.
*              <fs_bed_item>-todt = sysdate_local.
                  <fs_bed_item>-noofdays = <fs_bed_item>-todt - <fs_bed_item>-fromdt.
                  <fs_bed_item>-rate   = <fs_bed_item>-charge * <fs_bed_item>-noofdays.

                ENDIF.
              ENDIF.
              IF lv_last_bed_transfer IS NOT INITIAL.
                IF <fs_bed_item>-sl_no = lv_last_bed_transfer.
*              <fs_bed_item>-fromdt = ls_admission_new-eff_date.
                  IF <fs_bed_item>-todt IS INITIAL.
                    <fs_bed_item>-todt = sysdate_local.
                  ENDIF.
                  <fs_bed_item>-noofdays = <fs_bed_item>-todt - <fs_bed_item>-fromdt.
                  <fs_bed_item>-rate   = <fs_bed_item>-charge * <fs_bed_item>-noofdays.

                ENDIF.
              ENDIF.
              lv_netamount += <fs_bed_item>-rate.
            ENDIF.
          ENDLOOP.
          ls_bed_hdr-bednetamount = lv_netamount.
          ls_bed_hdr-eff_date = lv_currentdate.
          ls_bed_hdr-eff_time = lv_current_efftime.            "Change on 15.01.26
          DELETE zipd_bed_item FROM TABLE @lt_bed_item_del.
          MODIFY zipd_bed_item FROM TABLE @lt_bed_item.
          MODIFY zipd_bed FROM @ls_bed_hdr.
        ENDIF.
        IF update-zhims_i_ipd_adm IS NOT INITIAL.

          LOOP AT update-zhims_i_ipd_adm INTO DATA(ls_adm_upd).
            IF ls_adm_upd-patient_id IS NOT INITIAL.
              ls_adm_new-patient_id    = ls_adm_upd-patient_id.
            ELSE.
              ls_adm_new-patient_id    = ls_admission_new-patient_id.
            ENDIF.

            IF ls_adm_upd-adm_id IS NOT INITIAL.
              ls_adm_new-adm_id    = ls_adm_upd-adm_id.
            ELSE.
              ls_adm_new-adm_id    = ls_admission_new-adm_id.
            ENDIF.

            IF ls_adm_upd-chgbl_bed_typ IS NOT INITIAL.
              ls_adm_new-chgbl_bed_typ = ls_adm_upd-chgbl_bed_typ.
            ELSE.
              ls_adm_new-chgbl_bed_typ =  ls_admission_new-chgbl_bed_typ.
            ENDIF.
            IF ls_adm_upd-adm_date IS NOT INITIAL.
              ls_adm_new-adm_date      = ls_adm_upd-adm_date.
            ELSE.
              ls_adm_new-adm_date =  ls_admission_new-adm_date.
            ENDIF.
            IF ls_adm_upd-eff_date IS NOT INITIAL.
              ls_adm_new-eff_date      = ls_adm_upd-eff_date.
            ELSE.
              ls_adm_new-eff_date =  ls_admission_new-eff_date.
            ENDIF.
            IF ls_adm_upd-payer IS NOT INITIAL.
              ls_adm_new-payer      = ls_adm_upd-payer.
            ELSE.
              ls_adm_new-payer =  ls_admission_new-payer.
            ENDIF.
            IF ls_adm_upd-payerid IS NOT INITIAL.
              ls_adm_new-payerid      = ls_adm_upd-payerid.
            ELSE.
              ls_adm_new-payerid =  ls_admission_new-payerid.
            ENDIF.
            IF ls_adm_upd-payeruhid IS NOT INITIAL.
              ls_adm_new-payeruhid      = ls_adm_upd-payeruhid.
            ELSE.
              ls_adm_new-payeruhid =  ls_admission_new-payeruhid.
            ENDIF.
            IF ls_adm_upd-alloc_bed IS NOT INITIAL.
              ls_adm_new-alloc_bed      = ls_adm_upd-alloc_bed.
            ELSE.
              ls_adm_new-alloc_bed =  ls_admission_new-alloc_bed.
            ENDIF.
            IF ls_adm_upd-chgbl_rate_typ IS NOT INITIAL.           "changed by sudipta 30.07.25
              ls_adm_new-chgbl_rate_typ = ls_adm_upd-chgbl_rate_typ.
            ELSE.
              ls_adm_new-chgbl_rate_typ = ls_admission_new-chgbl_rate_typ.
            ENDIF.
*            ls_adm_new-alloc_bed     = ls_adm_upd-alloc_bed.
            CALL METHOD o_adjustrate->adjustpayer_rate( is_admission = ls_adm_new ).
            CLEAR ls_adm_upd.
          ENDLOOP.
        ENDIF.

      ENDIF.
    ENDIF.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""Bed Status 31.03.2024""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA(obj_bed) = NEW zcl_bed_master_api_handler( ).
    DATA: ls_bed        TYPE zbed_master_dtld,
*           ls_bed        TYPE ybed_master_scomm=>tys_zhims_c_zbed_master_dtldty,
          lt_bed_master TYPE TABLE OF zbed_master_dtld.

    SELECT FROM zvh_bed_availability FIELDS value_position, value_low  INTO TABLE @DATA(lt_availability).
    SORT: lt_availability BY value_position.
    DATA(lv_avl)   = lt_availability[ 1 ]-value_low.
    DATA(lv_rele)  = lt_availability[ 2 ]-value_low.
    DATA(lv_occu)  = lt_availability[ 3 ]-value_low.
    DATA(lv_temp)  = lt_availability[ 4 ]-value_low.
    DATA(lv_unavl) = lt_availability[ 5 ]-value_low.


    IF create-zhims_i_ipd_adm IS NOT INITIAL.
      READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
      ENTITY zhims_i_ipd_adm ALL FIELDS WITH CORRESPONDING #( create-zhims_i_ipd_adm )
      RESULT DATA(lt_created_admisson).

      LOOP AT lt_created_admisson INTO DATA(ls_ipdadm).
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @ls_ipdadm-patient_id
        INTO @DATA(lv_location).

        SELECT * FROM zbed_master_dtld
        WHERE bedid = @ls_ipdadm-alloc_bed
        AND location = @lv_location
        INTO TABLE  @lt_bed_master.


        ls_bed-bedid           = ls_ipdadm-alloc_bed.
        ls_bed-location        = lv_location.
        ls_bed-availability    = lv_occu.
        ls_bed-zlcllastchanged = ls_ipdadm-zlcllastchanged.
        ls_bed-zlastchanged    = ls_ipdadm-zlastchanged      .
        LOOP AT lt_bed_master INTO DATA(ls_bed_master).
          ls_bed-bed_type      = ls_bed_master-bed_type.
          ls_bed-floor         = ls_bed_master-floor.
          ls_bed-ward_no       = ls_bed_master-ward_no.
          ls_bed-ward_desc     = ls_bed_master-ward_desc.
          ls_bed-zcreatedby    = ls_bed_master-zcreatedby.
          ls_bed-zcreatedat    = ls_bed_master-zcreatedat.
        ENDLOOP.

        MODIFY zbed_master_dtld FROM @ls_bed.
*        TRY.
*            DATA(result) = obj_bed->bedmasterupdate( ls_bed = ls_bed ).
*          CATCH cx_static_check.
*            "handle exception
*        ENDTRY.
      ENDLOOP.
    ENDIF.
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

*    """""""""""""""""""""""""""""" Start Log Mechanism by Faruk """"""""""""""""""""""""""""""
    DATA: lt_zipd_adm            TYPE TABLE OF zipd_adm,
          lt_zipd_adm_log        TYPE TABLE OF zipd_adm_log,
          ls_zipd_adm_log_update TYPE zipd_adm_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZADM_LOG'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20,
          l_operation          TYPE c LENGTH 10.

    IF create-zhims_i_ipd_adm IS NOT INITIAL.
      lt_zipd_adm = CORRESPONDING #( create-zhims_i_ipd_adm ).
      l_operation = 'CREATE'.
    ELSEIF update-zhims_i_ipd_adm IS NOT INITIAL.
      lt_zipd_adm = CORRESPONDING #( update-zhims_i_ipd_adm ).
      l_operation = 'UPDATE'.
    ELSEIF delete-zhims_i_ipd_adm IS NOT INITIAL.
      lt_zipd_adm = CORRESPONDING #( delete-zhims_i_ipd_adm ).
      l_operation = 'DELETE'.
      DATA(l_del) = 'X'.
    ENDIF.

    IF lt_zipd_adm IS NOT INITIAL.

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

      LOOP AT lt_zipd_adm INTO DATA(ls_zipd_adm_log)
      GROUP BY (
                  client              = sy-mandt
         patient_id     = ls_zipd_adm_log-patient_id
         adm_id         = ls_zipd_adm_log-adm_id
         logid          = lv_number
         zdob           = ls_zipd_adm_log-zdob
         zage           = ls_zipd_adm_log-zage
         zage_unit      = ls_zipd_adm_log-zage_unit
         zblood_grp     = ls_zipd_adm_log-zblood_grp
         zgender        = ls_zipd_adm_log-zgender
         full_name      = ls_zipd_adm_log-full_name
         adm_date       = ls_zipd_adm_log-adm_date
         adm_time       = ls_zipd_adm_log-adm_time
         eff_date       = ls_zipd_adm_log-eff_date
         eff_time       = ls_zipd_adm_log-eff_time
         fr_name        = ls_zipd_adm_log-fr_name
         kp_fname       = ls_zipd_adm_log-kp_fname
         kp_mname       = ls_zipd_adm_log-kp_mname
         kp_lname       = ls_zipd_adm_log-kp_lname
         kp_age         = ls_zipd_adm_log-kp_age
         kp_phone       = ls_zipd_adm_log-kp_phone
         kp2_fname      = ls_zipd_adm_log-kp2_fname
         kp2_mname      = ls_zipd_adm_log-kp2_mname
         kp2_lname      = ls_zipd_adm_log-kp2_lname
         kp2_age        = ls_zipd_adm_log-kp2_age
         kp2_phone      = ls_zipd_adm_log-kp2_phone
         lcl_strt       = ls_zipd_adm_log-lcl_strt
         lcl_loc        = ls_zipd_adm_log-lcl_loc
         lcl_pin        = ls_zipd_adm_log-lcl_pin
         lcl_phone      = ls_zipd_adm_log-lcl_phone
         lcl_mobile     = ls_zipd_adm_log-lcl_mobile
         rel            = ls_zipd_adm_log-rel
         rel_fname      = ls_zipd_adm_log-rel_fname
         rel_mname      = ls_zipd_adm_log-rel_mname
         rel_lname      = ls_zipd_adm_log-rel_lname
         rel_strt       = ls_zipd_adm_log-rel_strt
         rel_loc        = ls_zipd_adm_log-rel_loc
         rel_city       = ls_zipd_adm_log-rel_city
         rel_pin        = ls_zipd_adm_log-rel_pin
         rel_phone      = ls_zipd_adm_log-rel_phone
         rel_mobile     = ls_zipd_adm_log-rel_mobile
         ext_ref_doc    = ls_zipd_adm_log-ext_ref_doc
         int_ref_doc    = ls_zipd_adm_log-int_ref_doc
         adm_under      = ls_zipd_adm_log-adm_under
         adm_underid    = ls_zipd_adm_log-adm_underid
         docdept        = ls_zipd_adm_log-docdept
         adm_under2     = ls_zipd_adm_log-adm_under2
         adm_under2id   = ls_zipd_adm_log-adm_under2id
         adm_under3     = ls_zipd_adm_log-adm_under3
         adm_under3id   = ls_zipd_adm_log-adm_under3id
         adm_under4     = ls_zipd_adm_log-adm_under4
         adm_under4id   = ls_zipd_adm_log-adm_under4id
         adm_under5     = ls_zipd_adm_log-adm_under5
         adm_under5id   = ls_zipd_adm_log-adm_under5id
         alloc_bed      = ls_zipd_adm_log-alloc_bed
         chgbl_bed_typ  = ls_zipd_adm_log-chgbl_bed_typ
         chgbl_rate_typ = ls_zipd_adm_log-chgbl_rate_typ
         occup          = ls_zipd_adm_log-occup
         card_no        = ls_zipd_adm_log-card_no
         name_on_card   = ls_zipd_adm_log-name_on_card
         retired        = ls_zipd_adm_log-retired
         ent            = ls_zipd_adm_log-ent
         office         = ls_zipd_adm_log-office
         food           = ls_zipd_adm_log-food
         mwater         = ls_zipd_adm_log-mwater
         news_paper     = ls_zipd_adm_log-news_paper
         payer          = ls_zipd_adm_log-payer
         payeruhid      = ls_zipd_adm_log-payeruhid
         payerid        = ls_zipd_adm_log-payerid
         division       = ls_zipd_adm_log-division
         tpa            = ls_zipd_adm_log-tpa
         ward_occ       = ls_zipd_adm_log-ward_occ
         ins_com        = ls_zipd_adm_log-ins_com
         pat_src        = ls_zipd_adm_log-pat_src
         adm_status     = ls_zipd_adm_log-adm_status
         bill_ipd       = ls_zipd_adm_log-bill_ipd
         bill_phar      = ls_zipd_adm_log-bill_phar
         card_type      = ls_zipd_adm_log-card_type
         dcard_no       = ls_zipd_adm_log-dcard_no
         zcnslr         = ls_zipd_adm_log-zcnslr
         pat_type       = ls_zipd_adm_log-pat_type
         pat_impr       = ls_zipd_adm_log-pat_impr
         ofc_code       = ls_zipd_adm_log-ofc_code
         uhid           = ls_zipd_adm_log-uhid
         inq            = ls_zipd_adm_log-inq
         payer_cat      = ls_zipd_adm_log-payer_cat
         attachment     = ls_zipd_adm_log-attachment
         mimetype       = ls_zipd_adm_log-mimetype
         filename       = ls_zipd_adm_log-filename
         striker_attachment = ls_zipd_adm_log-striker_attachment
         striker_mimetype   = ls_zipd_adm_log-striker_mimetype
         striker_filename   = ls_zipd_adm_log-striker_filename
         con_attachment     = ls_zipd_adm_log-con_attachment
         con_mimetype       = ls_zipd_adm_log-con_mimetype
         con_filename       = ls_zipd_adm_log-con_filename
         zchangedby         = sy-uname
         zchangeat          = local_date && local_time
         changing_operation = l_operation
         zcreatedby         = ls_zipd_adm_log-zcreatedby
         zcreatedat         = ls_zipd_adm_log-zcreatedat
         zchngdby           = ls_zipd_adm_log-zchngdby
         zlcllastchanged    = ls_zipd_adm_log-zlcllastchanged
         zlastchanged       = ls_zipd_adm_log-zlastchanged
                  )
                INTO ls_zipd_adm_log_update.
        APPEND ls_zipd_adm_log_update TO lt_zipd_adm_log.
      ENDLOOP.

      IF lt_zipd_adm_log IS NOT INITIAL.
        INSERT zipd_adm_log FROM TABLE @lt_zipd_adm_log.
      ENDIF.
    ENDIF.

*    """""""""""""""""""""""""""""" End Log Mechanism """"""""""""""""""""""""""""""
    "*    """""""""""""""""""""""""""""" Send SMS """"""""""""""""""""""""""""""
    " Execute the actual database insert for queued SMS messages
*    ZCL_SMS_SERVICE=>SAVE_QUEUE( ). " Commented out due to business dependency

  ENDMETHOD.


ENDCLASS.

CLASS lhc_zhims_i_ipd_adm DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_adm RESULT result.
    METHODS createpbill FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~createpbill.
    METHODS sysdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_adm~sysdate.
    METHODS createipdbed FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~createipdbed.
    METHODS update_bed_status FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~update_bed_status.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~mandatory_field.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_adm RESULT result.
    METHODS adm_output FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~adm_output.
    METHODS createuhid FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~createuhid.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_adm RESULT result.
*    METHODS STRIKER_PRINT FOR DETERMINE ON SAVE
*      IMPORTING KEYS FOR ZHIMS_I_IPD_ADM~STRIKER_PRINT.
    METHODS fetch_pat_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_adm~fetch_pat_data.
    METHODS path_lab_api FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~path_lab_api.
    METHODS adm_print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_adm~adm_print.
    METHODS checkduplication FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_adm~checkduplication.
    METHODS chargable_bed_type FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_adm~chargable_bed_type.
    METHODS print_striker FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_adm~print_striker.
    METHODS createbed FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~createbed.
    METHODS val_effectdate FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~val_effectdate.
    METHODS send_sms FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_adm~send_sms.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_adm.
*    METHODS print FOR MODIFY
*      IMPORTING keys FOR ACTION zhims_i_ipd_adm~print RESULT result.
    CONSTANTS: c_min  TYPE i VALUE 4000000,
               c_max  TYPE i VALUE 4999999,
               c_code TYPE char03 VALUE 'IPA'.


**********************************************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

**********************************************************************

ENDCLASS.

CLASS lhc_zhims_i_ipd_adm IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

*  METHOD print.
*  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE MAX( adm_id ) FROM zipd_adm INTO @DATA(max_adm).

    SELECT SINGLE MAX( adm_id ) FROM zipd_adm_dt INTO @DATA(max_adm_dt).
    DATA(id_max) = CONV i( max_adm+3(7) ).
    DATA(id_max1) = CONV i( max_adm_dt+3(7) ).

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
          entity-adm_id = |{ c_code }|  && |{ id_max }| .

          APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
          TO mapped-zhims_i_ipd_adm.
        ELSE.
          DATA: lv_object TYPE c LENGTH 10  VALUE  'ZIPD_ADM'.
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
              entity-adm_id = |{ c_code }|  && |{ lv_number }| .
              APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
   TO mapped-zhims_i_ipd_adm.
            CATCH cx_number_ranges INTO DATA(lr_error).

          ENDTRY.
        ENDIF.
      ENDIF.
*      entity-opd_bill =  id_max.
*       entity-opd_bill = |{ c_code }{ id_max ALPHA = OUT }|.

    ENDLOOP.

  ENDMETHOD.

  METHOD createpbill.
    DATA(obj_pbill) = NEW zcl_billhead_api_handler(  ).
    DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
          lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
          ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_adm).
    IF  lt_adm IS NOT INITIAL.
      ls_bill_hdr-patient_id = lt_adm[ 1 ]-patient_id.
      ls_bill_hdr-adm_id = lt_adm[ 1 ]-adm_id.
      ls_bill_hdr-cuky = 'INR'.
      ls_bill_head-patient_id = lt_adm[ 1 ]-patient_id.
*      ls_bill_head-adm_id = lt_adm[ 1 ]-adm_id.
      ls_bill_head-cuky = 'INR'.
*    ls_bill_hdr-either = 'Bill Head'.
      ls_bill_hdr-zdate = cl_abap_context_info=>get_system_date( ).
      ls_bill_hdr-has_active_entity = abap_true.
      ls_bill_hdr-is_active_entity = abap_true.
      ls_bill_hdr-has_draft_entity = abap_true.
      ls_bill_head-has_active_entity = abap_true.
      ls_bill_head-is_active_entity = abap_true.
      ls_bill_head-has_draft_entity = abap_true.
      SELECT DISTINCT billhead, subbillhead FROM zfinalbillhead INTO TABLE @DATA(lt_billhead_dtls).
      LOOP AT lt_billhead_dtls INTO DATA(ls_billhead_dtls).
        ls_bill_head-bill_head = ls_billhead_dtls-billhead.
        ls_bill_head-bill_subhead = ls_billhead_dtls-subbillhead.
        APPEND ls_bill_head TO lt_bill_head.
      ENDLOOP.

      TRY.
*          DATA(result) = obj_pbill->billheadcreate(
*                                      ls_bill_hdr = ls_bill_hdr
*                                      lt_bill_head = lt_bill_head
*                                      ).
        CATCH cx_static_check.
          "handle exception
      ENDTRY.

    ENDIF.

* SOC API

* EOC API
  ENDMETHOD.

  METHOD sysdate.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(ipd_adm)
     FAILED DATA(adm_failed).
    LOOP AT ipd_adm INTO DATA(ls_ipd).
      IF ls_ipd-adm_date IS INITIAL.
        DATA(lv_admdate) = sys_date.
      ELSE.
        lv_admdate = ls_ipd-adm_date.
      ENDIF.
      IF ls_ipd-adm_time IS INITIAL.
        DATA(lv_admtime) = systime_local.
      ELSE.
        lv_admtime = ls_ipd-adm_time.
      ENDIF.
      IF ls_ipd-eff_date IS INITIAL.
        DATA(lv_effdate) = sys_date.
      ELSE.
        lv_effdate = ls_ipd-eff_date.
      ENDIF.
      IF ls_ipd-eff_time IS INITIAL.
        DATA(lv_efftime) = systime_local.
      ELSE.
        lv_efftime = ls_ipd-eff_time.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
   ENTITY zhims_i_ipd_adm
   UPDATE
   FIELDS ( adm_date adm_time eff_date eff_time ) WITH
*   FIELDS ( adm_date adm_time eff_date eff_time ) WITH " Commented By Rajib for testing Admission on 04-02-2025
     VALUE #( FOR adm IN ipd_adm (

                   %key = adm-%key
                   %is_draft = adm-%is_draft
                   adm_date = lv_admdate
                   adm_time = lv_admtime
                   eff_date = lv_effdate
                   eff_time = lv_efftime
                %control = VALUE #(

                   adm_date            = if_abap_behv=>mk-on
                   adm_time            = if_abap_behv=>mk-on
*                   eff_date        = if_abap_behv=>mk-on " Commented By Rajib for testing Admission on 04-02-2025
                   eff_time      = if_abap_behv=>mk-on
                  ) ) )

     MAPPED DATA(mapped_resp)
     FAILED DATA(failed_resp)
     REPORTED  DATA(reported_resp).
  ENDMETHOD.
  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  " BED Creation
  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  METHOD createipdbed.
    DATA(obj_ipdbed) = NEW zcl_ipd_bed_api_handler(  ).
    DATA: ls_bed      TYPE zipd_bed_id=>tys_zhims_c_ipd_bedtype,
          ls_bed_item TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
   ENTITY zhims_i_ipd_adm  ALL FIELDS WITH
    CORRESPONDING #( keys )
   RESULT DATA(ipd_adm)
    FAILED DATA(adm_failed).
    LOOP AT ipd_adm INTO DATA(ls_ipdadm).
      SELECT SINGLE bed_type FROM zbed_master_dtld WHERE bedid = @ls_ipdadm-alloc_bed
      INTO @DATA(lv_bedtype).
      ls_bed-patient_id = ls_ipdadm-patient_id.
      ls_bed-adm_id = ls_ipdadm-adm_id.
      ls_bed-bed_id = ls_ipdadm-alloc_bed.
      ls_bed-bed_type = lv_bedtype.
      ls_bed-eff_date = ls_ipdadm-eff_date.
      ls_bed-eff_time = ls_ipdadm-eff_time.
      ls_bed-has_active_entity = abap_true.
      ls_bed-is_active_entity = abap_true.
      ls_bed-has_draft_entity = abap_true.
      ls_bed_item-patient_id = ls_ipdadm-patient_id.
      ls_bed_item-adm_id = ls_ipdadm-adm_id.
      ls_bed_item-has_active_entity = abap_true.
      ls_bed_item-is_active_entity = abap_true.
      ls_bed_item-has_draft_entity = abap_true.

      TRY.
*          DATA(result) = obj_ipdbed->ipdbeditemcreate( ls_bed      = ls_bed
*                                                       ls_bed_item = ls_bed_item ). " Commented By Rajib on 06-02-2025

          CLEAR : ls_bed.
        CATCH cx_static_check.
          "handle exception
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD update_bed_status.
*    DATA(obj_bed) = NEW zcl_bed_master_api_handler( ).
*    DATA: ls_bed        TYPE ybed_master_scomm=>tys_zhims_c_zbed_master_dtldty,
*          lt_bed_master TYPE TABLE OF zbed_master_dtld.
*
*    SELECT FROM zvh_bed_availability FIELDS value_position, value_low  INTO TABLE @DATA(lt_availability).
*    SORT: lt_availability BY value_position.
*    DATA(lv_avl)   = lt_availability[ 1 ]-value_low.
*    DATA(lv_rele)  = lt_availability[ 2 ]-value_low.
*    DATA(lv_occu)  = lt_availability[ 3 ]-value_low.
*    DATA(lv_temp)  = lt_availability[ 4 ]-value_low.
*    DATA(lv_unavl) = lt_availability[ 5 ]-value_low.
*
*
*    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
*     ENTITY zhims_i_ipd_adm  ALL FIELDS WITH
*      CORRESPONDING #( keys )
*     RESULT DATA(ipd_adm)
*      FAILED DATA(adm_failed).
*    LOOP AT ipd_adm INTO DATA(ls_ipdadm).
*
*      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
*      WHERE customerid = @ls_ipdadm-patient_id
*      INTO @DATA(lv_location).
*
*      SELECT * FROM zbed_master_dtld
*      WHERE bedid = @ls_ipdadm-alloc_bed
*      AND location = @lv_location
*      INTO TABLE  @lt_bed_master.
*
*
*      ls_bed-bedid           = ls_ipdadm-alloc_bed.
*      ls_bed-location        = lv_location.
*      ls_bed-availability    = lv_occu.
*      ls_bed-zlcllastchanged = ls_ipdadm-zlcllastchanged.
*      ls_bed-zlastchanged    = ls_ipdadm-zlastchanged      .
*      LOOP AT lt_bed_master INTO DATA(ls_bed_master).
*        ls_bed-bed_type      = ls_bed_master-bed_type.
*        ls_bed-floor         = ls_bed_master-floor.
*        ls_bed-ward_no       = ls_bed_master-ward_no.
*        ls_bed-ward_desc     = ls_bed_master-ward_desc.
*        ls_bed-zcreatedby    = ls_bed_master-zcreatedby.
*        ls_bed-zcreatedat    = ls_bed_master-zcreatedat.
*      ENDLOOP.
*      TRY.
*          DATA(result) = obj_bed->bedmasterupdate( ls_bed = ls_bed ).
*        CATCH cx_static_check.
*          "handle exception
*      ENDTRY.
*    ENDLOOP.

  ENDMETHOD.

  METHOD createuhid.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_adm.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_adm.
    DATA: lv_patid TYPE zhims_i_ipd_adm-patient_id.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).
      SELECT SINGLE MAX( adm_id ) FROM zipd_adm WHERE patient_id = @entity-patient_id INTO @DATA(max_adm).
      DATA error_name TYPE sxco_ad_object_name.

      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid = @entity-patient_id
      INTO @DATA(ls_reg).

      SELECT SINGLE diswardid FROM zipd_disward
      WHERE patientid = @ls_reg-customerid
      AND admissionid = @max_adm
      INTO @DATA(lv_disward).
      SELECT SINGLE zdischargeid  FROM zipd_discharge WHERE zadmissionid = @max_adm INTO @DATA(dischargeid).
      IF max_adm IS NOT INITIAL.
        IF lv_disward IS INITIAL.

          entity-patient_id = ls_reg-customerid.
          failed_error-%key = entity-%key.
          report_error-%element-%field-patient_id = if_abap_behv=>mk-on.

          error_name =  'Patient ID'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |PATIENT_ID| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | Already Admitted | ).
          APPEND report_error  TO reported-zhims_i_ipd_adm.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_adm.
          CLEAR: failed_error.

        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_adm.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_adm.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_adm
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_adm.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_medium_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_ipd_adm.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
        ENTITY zhims_i_ipd_adm ALL FIELDS
*        FIELDS ( ext_ref_doc int_ref_doc ) " changed by Sudipta on 16.04.25
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_ipd_adm).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDADM'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT lt_ipd_adm INTO DATA(ls_ipd_adm).

      SELECT SINGLE * FROM zipd_discharge
       WHERE zpatientid = @ls_ipd_adm-patient_id
       AND zadmissionid = @ls_ipd_adm-adm_id
       INTO @DATA(ls_discharge).

      SELECT SINGLE * FROM zipd_adm
      WHERE patient_id = @ls_ipd_adm-patient_id
      AND adm_id = @ls_ipd_adm-adm_id
      INTO @DATA(ls_adm).

      APPEND VALUE #(
      %tky = ls_ipd_adm-%tky
         %field-int_ref_doc =  COND #(

                                      WHEN ls_ipd_adm-ext_ref_doc IS NOT INITIAL AND ls_ipd_adm-int_ref_doc IS INITIAL
                                        THEN if_abap_behv=>fc-f-read_only
                                        ELSE if_abap_behv=>fc-f-unrestricted )
         %field-ext_ref_doc = COND #( WHEN ls_ipd_adm-int_ref_doc IS NOT INITIAL AND ls_ipd_adm-ext_ref_doc IS INITIAL
                                        THEN if_abap_behv=>fc-f-read_only
                                        ELSE if_abap_behv=>fc-f-unrestricted )
         %field-eff_date    = COND #( WHEN ls_adm IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
         %field-adm_date    = COND #( WHEN ls_adm IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
         %field-eff_time    = COND #( WHEN ls_adm IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
         %field-adm_time    = COND #( WHEN ls_adm IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
         %action-edit  = COND #( WHEN (   ls_discharge-zdischargeid IS INITIAL
                                  AND ls_auth-updateflag = abap_true ) OR ls_adm IS INITIAL   " changed by Sudipta
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
         %update = COND #(  WHEN (   ls_discharge-zdischargeid IS INITIAL
                                  AND ls_auth-updateflag = abap_true ) OR ls_adm IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
         %delete = COND #(  WHEN (   ls_discharge-zdischargeid IS INITIAL
                                  AND ls_auth-deleteflag = abap_true ) OR ls_adm IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
          %action-print_striker  = COND #( WHEN ls_ipd_adm-%is_draft = if_abap_behv=>mk-off
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
          %action-adm_print  = COND #( WHEN ls_ipd_adm-%is_draft = if_abap_behv=>mk-off
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
         ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD adm_output.


  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDADM'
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

*  METHOD STRIKER_PRINT.

*    TYPES: BEGIN OF ty_xml,
*             pat_full_name TYPE zipd_adm-full_name,
*             pat_title     TYPE zpatient_reg-ztitle,
*             adm_id        TYPE zipd_adm-adm_id,
*           END OF ty_xml.
*
*    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
*          wa_xml TYPE ty_xml.
*
*    TYPES :
*      BEGIN OF ty_schema_body,
*        xsd_schema  TYPE xstring,
*        schema_name TYPE c LENGTH 30,
*        note        TYPE c LENGTH 280,
*      END OF ty_schema_body,
*      BEGIN OF ty_schema_body_in,
*        xsd_schema  TYPE string,
*        schema_name TYPE c LENGTH 30,
*        note        TYPE c LENGTH 280,
*      END OF ty_schema_body_in,
*      BEGIN OF ty_template_body,
*        xdp_template        TYPE xstring,
*        template_name       TYPE c LENGTH 30,
*        description         TYPE c LENGTH 280,
*        note                TYPE c LENGTH 280,
*        locale              TYPE c LENGTH 6,
*        language            TYPE c LENGTH 280,
*        master_language     TYPE c LENGTH 280,
*        business_area       TYPE c LENGTH 280,
*        business_department TYPE c LENGTH 280,
*      END OF ty_template_body,
*      BEGIN OF ty_template_body_in,
*        xdp_template        TYPE string,
*        template_name       TYPE c LENGTH 30,
*        description         TYPE c LENGTH 280,
*        note                TYPE c LENGTH 280,
*        locale              TYPE c LENGTH 6,
*        language            TYPE c LENGTH 280,
*        master_language     TYPE c LENGTH 280,
*        business_area       TYPE c LENGTH 280,
*        business_department TYPE c LENGTH 280,
*      END OF ty_template_body_in,
*      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
*      BEGIN OF ty_form_body,
*        form_name   TYPE c LENGTH 30,
*        description TYPE c LENGTH 280,
*        note        TYPE c LENGTH 30,
*      END OF ty_form_body,
*      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
*      BEGIN OF ty_version_history,
*        version_object_id      TYPE string,
*        version_number         TYPE string,
*        is_latest_version      TYPE abap_boolean,
*        last_modification_date TYPE string,
*      END OF ty_version_history,
*      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.
*
*    DATA: rs_form TYPE ty_form_body.
*    DATA: rs_form_rcpt TYPE ty_form_body.
*    DATA: rs_template TYPE ty_template_body.
*    DATA: rs_template_rcpt TYPE ty_template_body.
*
*    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
*      ENTITY zhims_i_ipd_adm  ALL FIELDS WITH
*       CORRESPONDING #( keys )
*      RESULT DATA(lt_adm_pdf)           "Admission
*       FAILED DATA(lt_adm_pdf_failed).
*
*    LOOP AT lt_adm_pdf ASSIGNING FIELD-SYMBOL(<fs_adm_pdf>).
*
*      SELECT SINGLE ztitle FROM zpatient_reg
*      WHERE customerid EQ @<fs_adm_pdf>-patient_id
*      INTO @DATA(lv_title).
*
*      wa_xml-pat_full_name  = <fs_adm_pdf>-full_name.
*      wa_xml-adm_id         = <fs_adm_pdf>-adm_id.
*      wa_xml-pat_title      = lv_title.
*
*      CLEAR lv_title.
*
*    ENDLOOP.
*
*    DATA: ls_cookies TYPE if_web_http_request=>cookies .
*    DATA: base64encoder TYPE REF TO cl_web_http_utility.
*    DATA(demo_mode) = abap_false.
*
*    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
*    DATA tpuser TYPE string.
*    DATA tppassword TYPE string.
*
*    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( name = 'x-csrf-token' value = 'fetch' )
*                                  ).
*
*    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.
*
*    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
*
*    CALL TRANSFORMATION zyipd_admission_striker SOURCE root = wa_xml  RESULT XML lo_xml_conv.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination) =
*             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .
*
*        "adding headers
*        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
*        lo_web_http_request->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'token_type' value = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*
*        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
*        DATA(http_status_code) = http_response->get_status( ).
*        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).
*
*
*        DATA(cookies) = http_response->get_cookies(  ).
*        DATA(http_response_body) =  http_response->get_text( ).
*
*        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
*                              ( name = 'x-csrf-token' value =  x_csrf_token )
*                              ).
*        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
*          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
*                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
*        ENDLOOP.
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*        "set request method and execute request
*        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
*        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
*        DATA(lv_response) = lo_web_http_response->get_text( ).
*        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*    SPLIT lv_response AT ',' INTO TABLE DATA(itab).
*
*    LOOP AT itab INTO DATA(ls_tab).
*
*      IF sy-tabix EQ 1.
*        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(w_len) = strlen( ls_tab ).
*        w_len = w_len - 1.
**        subtract 1 from W_LEN.
*        DATA(lv_token) = ls_tab+0(w_len).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.
*
*      ENDIF.
*
*    ENDLOOP.
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination2) =
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_ADMISSION_STRIKER' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .
*
*        "adding headers
*        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
*        lo_web_http_request2->set_header_fields( VALUE #(
*        (  name = if_web_http_header=>authorization value = bearer_token )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = if_web_http_header=>accept value = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error.
*            "handle exception
*        ENDTRY.
*        DATA(lv_response2) = lo_web_http_response2->get_text( ).
*
*
*        DATA lr_data TYPE REF TO data.
*        lr_data = /ui2/cl_json=>generate(
*          json = lv_response2
*          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*        ).
*        IF lr_data IS BOUND.
*          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
*          __json2abap(
*            EXPORTING
*              ir_input_data = <data>
*            CHANGING
*              cr_abap_data = rs_form
*          ).
*
*        ENDIF.
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*
*    ENDTRY.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination3) =
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_ADMISSION_STRIKER/templates/ZYIPD_ADMISSION_STRIKER' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .
*
*        "adding headers
*        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
*        lo_web_http_request3->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = bearer_token )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'Content-Type' value = 'application/json' )
*         ) ).
*
**        TRY.
**            LO_WEB_HTTP_REQUEST3->SET_TEXT(
**'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_ADMISSION_STRIKER/ZYIPD_ADMISSION_STRIKER"}' ).
**          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).
**
**        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).
*
*        ENDTRY.
*        DATA(lv_response3) = lo_web_http_response3->get_text( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*
*    DATA lr_data2 TYPE REF TO data.
*    lr_data2 = /ui2/cl_json=>generate(
*  json = lv_response3
*  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*).
*    IF lr_data2 IS BOUND.
*      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
*      __json2abap(
*          EXPORTING
*            ir_input_data = <data2_opd>
*          CHANGING
*            cr_abap_data = rs_template
*      ).
*    ENDIF.
*
***********************************************************************
*
***********************************************************************
*    DATA(ls_output) = lo_xml_conv->get_output(  ).
*    TRY.
*        cl_fp_ads_util=>render_pdf(
*          EXPORTING
*            iv_locale       = 'en_US'
**            iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output
*            iv_xdp_layout   = rs_template-xdp_template
*            is_options      = VALUE #(
*              trace_level = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdf          = DATA(lv_pdf)
*        ).
*
*      CATCH cx_fp_ads_util.
*        "handle exception
*    ENDTRY.
*
*    <fs_adm_pdf>-striker_attachment = lv_pdf.
*    <fs_adm_pdf>-striker_mimetype = 'APPLICATION/PDF'.
*
*    CONCATENATE 'Striker_'  <fs_adm_pdf>-adm_id '.PDF' INTO <fs_adm_pdf>-striker_filename.
*
*    MODIFY ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
*    ENTITY zhims_i_ipd_adm
*    UPDATE FIELDS ( striker_attachment striker_mimetype striker_filename )
*    WITH CORRESPONDING #( lt_adm_pdf )
*    REPORTED DATA(report_pdf)
*    FAILED DATA(failed_pdf).

*  ENDMETHOD.

  METHOD fetch_pat_data.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_adm, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_adm,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_adm.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
      ENTITY zhims_i_ipd_adm ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_final).

    LOOP AT it_final INTO DATA(ls_final).
      SELECT SINGLE * FROM zvh_adm_reg
      WHERE customerid = @ls_final-patient_id
      INTO @DATA(ls_reg).

*      SELECT SINGLE * FROM zvh_bedid
*      WHERE Bedid = @ls_final-alloc_bed
*      INTO @DATA(ls_bed).

      MODIFY ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
     UPDATE
     FIELDS ( zage zage_unit zdob zblood_grp zgender ) WITH
       VALUE #(   (
                     %key     = ls_final-%key
                     %is_draft = ls_final-%is_draft
                     patient_id = ls_final-patient_id
                     adm_id = ls_final-adm_id
                     zage = ls_reg-zage
                     zage_unit = ls_reg-zage_unit
                     zdob = ls_reg-zdob
                     zblood_grp = ls_reg-zblood_grp
                     zgender = ls_reg-zgender
*                     chgbl_bed_typ = ls_bed-Ratetype
*                     full_name = ls_reg-zfname

                  %control = VALUE #(
*
                     zage    = if_abap_behv=>mk-on
                     zage_unit    = if_abap_behv=>mk-on
                     zdob    = if_abap_behv=>mk-on
                     zblood_grp    = if_abap_behv=>mk-on
                     zgender    = if_abap_behv=>mk-on
*                     chgbl_bed_typ    = if_abap_behv=>mk-on

                    ) ) )
       MAPPED mapped_resp
       FAILED failed_resp
       REPORTED  reported_resp.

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
    DATA: wa_path_lab TYPE ty_path_lab,
          lv_url      TYPE string.      "10-04-2026
    DATA: ls_api_log TYPE zpat_api_log. "10-04-2026

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
      ENTITY zhims_i_ipd_adm ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_final_lab).

    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_path_lab>).

      SELECT SINGLE ztitle,zfname, zmname, zlname, zreligion, zdob,zage,zage_unit,
                    zgender,zstr_adr,zlocality, zps, zcity, zpin_code, zmob, zemail
                     FROM zpatient_reg
        WHERE customerid EQ @<fs_path_lab>-patient_id INTO ( @DATA(lv_title), @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @DATA(lv_religion), @DATA(lv_dob),
        @DATA(lv_age), @DATA(lv_age_unit), @DATA(lv_gender), @DATA(lv_str_add), @DATA(lv_local), @DATA(lv_ps), @DATA(lv_city), @DATA(lv_pin_code),
        @DATA(lv_mobile), @DATA(lv_email) ).


      CONCATENATE lv_str_add lv_local lv_ps lv_city lv_pin_code INTO wa_path_lab-address SEPARATED BY space.

      IF lv_gender = 'MALE'.
        wa_path_lab-gender = 'M'.
      ELSEIF lv_gender = 'FEMALE'.
        wa_path_lab-gender = 'F'.
      ENDIF.
      ls_api_log-patientid         = <fs_path_lab>-patient_id.
      ls_api_log-customerid      = <fs_path_lab>-adm_id.
      SHIFT lv_age LEFT DELETING LEADING '0'.

      wa_path_lab-pcode             = <fs_path_lab>-patient_id.
      wa_path_lab-title             = lv_title.
      wa_path_lab-fname             = lv_fname.
      wa_path_lab-mname             = lv_mname.
      wa_path_lab-lname             = lv_lname.
      wa_path_lab-dateofbirth       = lv_dob.
      wa_path_lab-age               = lv_age.
      wa_path_lab-age_unit          = lv_age_unit.
      wa_path_lab-mobile_no         = lv_mobile.
      wa_path_lab-emailid           = lv_email.
      wa_path_lab-admissiondate     = <fs_path_lab>-adm_date.
      wa_path_lab-dischargedate     = ''.
      wa_path_lab-ipdopdno          = <fs_path_lab>-adm_id.
      wa_path_lab-bedno             = <fs_path_lab>-alloc_bed.
      wa_path_lab-underdoctor       = <fs_path_lab>-adm_under.
      wa_path_lab-casehistory       = ''.
      CONCATENATE <fs_path_lab>-kp_fname <fs_path_lab>-kp_mname <fs_path_lab>-kp_lname INTO wa_path_lab-keyperson1name SEPARATED BY space.
      wa_path_lab-keyperson1mobile  = <fs_path_lab>-kp_phone.
      CONCATENATE <fs_path_lab>-kp2_fname <fs_path_lab>-kp2_mname <fs_path_lab>-kp2_lname INTO wa_path_lab-keyperson2name SEPARATED BY space.
      wa_path_lab-keyperson2mobile  = <fs_path_lab>-kp2_phone.
      CONCATENATE <fs_path_lab>-rel_fname <fs_path_lab>-rel_mname <fs_path_lab>-rel_lname INTO wa_path_lab-guardianname SEPARATED BY space.
      wa_path_lab-guardianmobile    = <fs_path_lab>-rel_mobile.
      wa_path_lab-patienttype       = <fs_path_lab>-payer.
      wa_path_lab-corporatename     = <fs_path_lab>-payeruhid.
      wa_path_lab-plant             = 'KL01'.




      wa_final-limsauthkey = 'HMSAh!Q1s74e'.
      MOVE-CORRESPONDING wa_path_lab TO wa_final-data.

      DATA lr_data_rcpt TYPE REF TO data.
      DATA: iv_xstring  TYPE xstring .
      DATA(ld_json) = /ui2/cl_json=>serialize( data = wa_final ).
      ld_json = /ui2/cl_json=>serialize( data          = wa_final
*                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                     format_output = abap_true ).
      IF ld_json IS NOT INITIAL.
        TRY.
            DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime1).
        CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(sys_time).
        CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(sys_date).

        " --- 1. NEW: Fetch User Info ---
        DATA(lv_userid)   = cl_abap_context_info=>get_user_technical_name( ).
        TRY.
            DATA(lv_username) = cl_abap_context_info=>get_user_formatted_name( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.

        ls_api_log-client         = '100'.
        ls_api_log-system_date    = sys_date.
        ls_api_log-system_time    = sys_time.
        ls_api_log-json           = ld_json.
        ls_api_log-zdate          = sys_date.
        ls_api_log-ztime          = sys_time.
        " --- NEW: Assign User Info to Log ---
        ls_api_log-zcreatedby   = lv_userid.
      ENDIF.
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
          DATA(lv_status) = http_response->get_status( ).
          DATA(response)  =  lo_web_http_client->get_http_request( )->get_text( ).
          " --- NEW: Capture Status and Response Text ---
          ls_api_log-statuscode   = lv_status-code.
          ls_api_log-responsetext = response.

          " --- CHECK RESPONSE ---
          IF response IS NOT INITIAL AND lv_status-code = '200'.
            " SUCCESS CASE
            ls_api_log-flag = 'X'.
          ELSE.
            " FAILURE CASE
            ls_api_log-flag = ''.
          ENDIF.
          IF ls_api_log IS NOT INITIAL.

            MODIFY ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
             ENTITY zhims_i_ipd_adm
               CREATE BY \_log
                 AUTO FILL CID
                 " Added fields: StatusCode, ResponseText
                 FIELDS ( patientid customerid  zdate ztime url json
                 flag systemdate systemtime  statuscode triggered responsetext zcreatedby )
                 WITH VALUE #(
                  FOR ls_c IN it_final_lab WHERE ( patient_id = <fs_path_lab>-patient_id )
                     ( %is_draft = ls_c-%is_draft
                      %key      = ls_c-%key
                       %target   = VALUE #(
                         ( %is_draft  = ls_c-%is_draft
                           patientid    = ls_api_log-patientid
                           customerid   = ls_api_log-customerid
                           zdate        = ls_api_log-zdate
                           ztime        = ls_api_log-ztime
                           url          = ls_api_log-url
                           json         = ls_api_log-json
                           flag         = ls_api_log-flag
                           systemdate   = ls_api_log-system_date
                           systemtime   = ls_api_log-system_time
                           triggered    = 'IPDADM'

                           " New Assignments
                             statuscode   = ls_api_log-statuscode
                             responsetext = ls_api_log-responsetext
                             zcreatedby  = ls_api_log-zcreatedby

                           %control = VALUE #(
                             patientid    = if_abap_behv=>mk-on
                             customerid   = if_abap_behv=>mk-on
                             zdate        = if_abap_behv=>mk-on
                             ztime        = if_abap_behv=>mk-on
                             url          = if_abap_behv=>mk-on
                             json         = if_abap_behv=>mk-on
                             flag         = if_abap_behv=>mk-on
                             systemdate   = if_abap_behv=>mk-on
                             systemtime   = if_abap_behv=>mk-on
                             triggered    = if_abap_behv=>mk-on

                             " New Controls
                               statuscode   = if_abap_behv=>mk-on
                               responsetext  = if_abap_behv=>mk-on
                               zcreatedby   = if_abap_behv=>mk-on
                           )
                         )
                       )
                     )
                 )
                 REPORTED DATA(it_reported)
                 FAILED DATA(it_failed)
                 MAPPED DATA(it_mapped).
          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
          APPEND VALUE #(
                       %tky = <fs_path_lab>-%tky
                       %msg = new_message_with_text(
                                severity = if_abap_behv_message=>severity-error
                                text     = 'API Connection Error.'
                              )
                     ) TO reported-zhims_i_ipd_adm.
      ENDTRY.
    ENDLOOP.
**************************************************************************************************************************************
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
          l_url = 'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=NEW_PATIENT_ADMIT'.
        ELSE.
          l_token = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/generate-token'.
          l_url = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/patient-event?eventType=NEW_PATIENT_ADMIT'.
        ENDIF.

*        DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url(
*            'https://sap-integration.desunhospital.com/api/sap-integration/generate-token' ).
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

          "============================================================
          " STEP 3: Task a new Request using Token
          "============================================================
*          DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*              'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=NEW_PATIENT_ADMIT' ).
          DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url( l_url ).

          DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
              lo_task_destination ).

          DATA(lo_task_request) = lo_task_client->get_http_request( ).

          lo_task_request->set_header_fields( VALUE #(
              ( name = 'Content-Type'   value = 'application/json' )
              ( name = 'Authorization'  value = |Bearer { lv_token }| )
          ) ).
          READ TABLE it_final_lab ASSIGNING <fs_path_lab> INDEX 1.

          IF sy-subrc IS INITIAL.
            DATA(lv_date) = |{ <fs_path_lab>-adm_date+6(2) }{ <fs_path_lab>-adm_date+4(2) }{ <fs_path_lab>-adm_date+0(4) }|.
            DATA(lv_payload) = `[` &&
              `{` &&
                `"ITEM":"NEW_PATIENT_ADMIT",` &&
                `"EPISODE_ID":"` && <fs_path_lab>-adm_id && `",` &&
                `"UHID":"` && <fs_path_lab>-patient_id && `",` &&
                `"PATIENT_NAME":"` && lv_title && `. ` && lv_fname && ` ` && lv_lname && `",` &&
                `"HOSPITAL_NAME":"Desun Hospital Kolkata",` &&
                `"IS_DEPENDENT":"N",` &&
                `"BENEFICIARY_NAME":"` && <fs_path_lab>-rel_fname && `. ` && <fs_path_lab>-rel_mname && ` ` && <fs_path_lab>-rel_lname && `",` &&
                `"PAYER_GROUP":"` && <fs_path_lab>-payeruhid && `",` &&
                `"ADMISSION_DATE":"` && lv_date && `",` &&
                `"ADMISSION_TIME":"` && <fs_path_lab>-adm_time && `",` &&
                `"CURRENT_BED":"` && <fs_path_lab>-alloc_bed && `",` &&
                `"WARD":"` && `",` &&
                `"DOCTOR_NAME":"` && <fs_path_lab>-adm_under && `"` &&
              `}` &&
            `]`.
          ENDIF.

          DATA(lv_trigger_api) = abap_false.
          SELECT SINGLE * FROM zhims_i_ipd_adm WHERE adm_id = @<fs_path_lab>-adm_id INTO @DATA(ls_old).
          IF sy-subrc IS INITIAL.
            IF ls_old-full_name    <> <fs_path_lab>-full_name OR
               ls_old-rel_fname    <> <fs_path_lab>-rel_fname OR
               ls_old-rel_mname    <> <fs_path_lab>-rel_mname OR
               ls_old-rel_lname    <> <fs_path_lab>-rel_lname OR
               ls_old-payeruhid    <> <fs_path_lab>-payeruhid OR
               ls_old-adm_date    <> <fs_path_lab>-adm_date OR
               ls_old-adm_time    <> <fs_path_lab>-adm_time OR
               ls_old-alloc_bed   <> <fs_path_lab>-alloc_bed OR
               ls_old-adm_under   <> <fs_path_lab>-adm_under .

              lv_trigger_api = abap_true.
            ENDIF.
          ELSE.
            lv_trigger_api = abap_true.
          ENDIF.

          IF lv_trigger_api = abap_true.

            lo_task_request->set_text( lv_payload ).

            DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).

            DATA(lv_task_status) = lo_task_response->get_status( ).
            DATA(lv_task_body)   = lo_task_response->get_text( ).

          ENDIF.
*        out->write( |Task API Status: { lv_task_status-code }| ).
*        out->write( |Task Response: { lv_task_body }| ).

          lo_task_client->close( ).

          ls_table = VALUE zapi_data_log(
            timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
            createdby = sy-uname
            url       = 'NEW_PATIENT_ADMIT'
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

  METHOD adm_print.


    TYPES: BEGIN OF ty_adm,
             inp_no        TYPE zadm_id,
             cupon_no      TYPE c LENGTH 10,
             adm_date      TYPE zvdate,
             adm_time      TYPE ztime,
             pat_name      TYPE c LENGTH 80,
             religion      TYPE zreligion,
             parmant_add   TYPE c LENGTH 100,
             polic_sta     TYPE c LENGTH 80,
             phone_no      TYPE c LENGTH 13,
             father_spouse TYPE c LENGTH 70,
             key_per1      TYPE c LENGTH 100,
             locl_add      TYPE c LENGTH 100,
             gurdian_name  TYPE c LENGTH 80,
             gurdian_add   TYPE c LENGTH 100,
             nature        TYPE c LENGTH 30,
             food_habit    TYPE zfood,
             ref_doc       TYPE zext_doctor,
             key_per2      TYPE c LENGTH 80,
             pat_code      TYPE zpatient_id,
             bed_no        TYPE zalloc_bed,
             sex           TYPE zgender,
             age           TYPE c LENGTH 40,
             occup         TYPE zoccup,
             city          TYPE zcity,
             dist          TYPE c LENGTH 50,
             country       TYPE c LENGTH 50,
             pin_code      TYPE c LENGTH 6,
             mobile        TYPE zphone_no,
             loc_con_no    TYPE zphone_no,
             relation      TYPE zrel,
             gurdian_con   TYPE zphone_no,
             specifics     TYPE c LENGTH 80,
             adm_doc       TYPE c LENGTH 140,
             hospital_case TYPE c LENGTH 20,
           END OF ty_adm.


    DATA: wa_adm TYPE ty_adm.

    DATA: lv_age    TYPE zage,
          lv_gender TYPE zgender.

    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.
**********************************************************************
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_adm_pdf).

    .

    LOOP AT it_adm_pdf ASSIGNING FIELD-SYMBOL(<fs_adm_pdf>).
      SELECT SINGLE ztitle, zdob, zage, zage_unit, zgender, zfname, zmname, zlname, zreligion,
                    zstr_adr,zlocality, zps, zcity, zpin_code, zmob
                     FROM zpatient_reg
        WHERE customerid EQ @<fs_adm_pdf>-patient_id INTO ( @DATA(lv_title), @DATA(lv_dob), @<fs_adm_pdf>-zage, @<fs_adm_pdf>-zage_unit, @DATA(lv_sex),
                                                            @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @DATA(lv_religion), @DATA(lv_str_add),
                                                            @DATA(lv_local), @DATA(lv_ps), @DATA(lv_city), @DATA(lv_pin_code), @DATA(lv_mob) ).
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
              WHERE customerid EQ @<fs_adm_pdf>-patient_id INTO @DATA(lv_location).
      DATA(obj_class) = NEW zdate_to_age(  ).
*      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      CONCATENATE lv_title lv_fname lv_mname lv_lname INTO wa_adm-pat_name SEPARATED BY space.
      CONCATENATE lv_str_add lv_local  INTO wa_adm-parmant_add SEPARATED BY space.
      SHIFT <fs_adm_pdf>-lcl_pin LEFT DELETING LEADING '0'.
      CONCATENATE <fs_adm_pdf>-kp_fname <fs_adm_pdf>-kp_mname <fs_adm_pdf>-kp_lname INTO wa_adm-key_per1 SEPARATED BY space.
      CONCATENATE <fs_adm_pdf>-lcl_strt <fs_adm_pdf>-lcl_loc <fs_adm_pdf>-lcl_pin INTO wa_adm-locl_add SEPARATED BY space.
      CONCATENATE <fs_adm_pdf>-rel_strt <fs_adm_pdf>-rel_loc <fs_adm_pdf>-rel_pin INTO wa_adm-gurdian_add.
      CONCATENATE <fs_adm_pdf>-kp2_fname <fs_adm_pdf>-kp2_mname <fs_adm_pdf>-kp2_lname INTO wa_adm-key_per2 SEPARATED BY space.
      CONCATENATE  <fs_adm_pdf>-rel_fname  <fs_adm_pdf>-rel_mname  <fs_adm_pdf>-rel_lname INTO  wa_adm-gurdian_name SEPARATED BY space.

      wa_adm-inp_no = <fs_adm_pdf>-adm_id.
* wa_adm-cupon_no = <fs_adm_pdf>-
      wa_adm-adm_date = <fs_adm_pdf>-eff_date.
      wa_adm-adm_time = <fs_adm_pdf>-eff_time.
      wa_adm-religion = lv_religion.
      wa_adm-polic_sta = lv_ps.
      wa_adm-phone_no = <fs_adm_pdf>-kp_phone.
      wa_adm-father_spouse = <fs_adm_pdf>-fr_name.
*      wa_adm-gurdian_con = <fs_adm_pdf>-rel_mobile.
      IF <fs_adm_pdf>-payer = 'ZCGH'.
        wa_adm-nature = 'CGHS'.
      ELSEIF <fs_adm_pdf>-payer = 'ZCOR'.
        wa_adm-nature = 'CORPORATE'.
      ELSEIF <fs_adm_pdf>-payer = 'ZIND'.
        wa_adm-nature = 'INDIVIDUAL/HOSPITAL'.
      ELSEIF <fs_adm_pdf>-payer = 'ZINS'.
        wa_adm-nature = 'INSURANCE'.
      ELSEIF <fs_adm_pdf>-payer = 'ZTPA'.
        wa_adm-nature = 'TPA'.
      ELSEIF <fs_adm_pdf>-payer = 'ZTPC'.
        wa_adm-nature = 'TPA CORPORATE'.
      ELSEIF <fs_adm_pdf>-payer = 'ZWBH'.
        wa_adm-nature = 'WBHS'.
      ELSEIF <fs_adm_pdf>-payer = 'ZPPN'.
        wa_adm-nature = 'GI-PPI TP'.

      ENDIF.

      wa_adm-specifics = <fs_adm_pdf>-payeruhid.

      wa_adm-food_habit = <fs_adm_pdf>-food.
      IF <fs_adm_pdf>-int_ref_doc IS NOT INITIAL.
        wa_adm-ref_doc = <fs_adm_pdf>-int_ref_doc.
      ELSEIF <fs_adm_pdf>-ext_ref_doc IS NOT INITIAL.
        wa_adm-ref_doc = <fs_adm_pdf>-ext_ref_doc.
      ENDIF.

      wa_adm-pat_code = <fs_adm_pdf>-patient_id.
      wa_adm-bed_no = <fs_adm_pdf>-alloc_bed.
      wa_adm-sex = lv_sex.

      IF lv_dob IS NOT INITIAL.
        CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_adm-age SEPARATED BY space.
      ELSE.
        lv_age = <fs_adm_pdf>-zage.
        SHIFT lv_age LEFT DELETING LEADING '0'.
        CONCATENATE lv_age <fs_adm_pdf>-zage_unit INTO wa_adm-age SEPARATED BY space.
      ENDIF.
      wa_adm-occup = <fs_adm_pdf>-occup.
      wa_adm-city = lv_city.
*      WA_ADM-DIST = <FS_ADM_PDF>-REL_CITY.
* wa_adm-country = <fs_adm_pdf>-
      wa_adm-pin_code = lv_pin_code.
      SHIFT wa_adm-pin_code LEFT DELETING LEADING '0'.
      wa_adm-mobile = lv_mob.
      wa_adm-loc_con_no = <fs_adm_pdf>-kp2_phone.
      wa_adm-relation = <fs_adm_pdf>-rel.
      wa_adm-gurdian_con = <fs_adm_pdf>-rel_mobile.
* wa_adm-specifics = <fs_adm_pdf>-
      wa_adm-hospital_case = <fs_adm_pdf>-adm_status.

      DATA(lt_parts) = VALUE string_table( ).

      IF <fs_adm_pdf>-adm_under  IS NOT INITIAL. APPEND CONV string( <fs_adm_pdf>-adm_under )  TO lt_parts. ENDIF.
      IF <fs_adm_pdf>-adm_under2 IS NOT INITIAL. APPEND CONV string( <fs_adm_pdf>-adm_under2 ) TO lt_parts. ENDIF.
      IF <fs_adm_pdf>-adm_under3 IS NOT INITIAL. APPEND CONV string( <fs_adm_pdf>-adm_under3 ) TO lt_parts. ENDIF.
      IF <fs_adm_pdf>-adm_under4 IS NOT INITIAL. APPEND CONV string( <fs_adm_pdf>-adm_under4 ) TO lt_parts. ENDIF.
      IF <fs_adm_pdf>-adm_under5 IS NOT INITIAL. APPEND CONV string( <fs_adm_pdf>-adm_under5 ) TO lt_parts. ENDIF.

      wa_adm-adm_doc = concat_lines_of( table = lt_parts sep = `, ` ).
*      SELECT SINGLE name FROM zpayer_rate_hd WHERE payer = @<fs_adm_pdf>-payer INTO @wa_adm-specifics.

    ENDLOOP.



    DATA: ls_cookies_rcpt TYPE if_web_http_request=>cookies .
    DATA: base64encoder_rcpt TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.


    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                  ( name = 'x-csrf-token' value = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                  ).


    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination_rcpt) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_rcpt ) .

        "adding headers
        DATA(lo_web_http_request_rcpt) = lo_web_http_client_rcpt->get_http_request( ).
        lo_web_http_request_rcpt->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client_rcpt->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code_rcpt) = http_response_rcpt->get_status( ).
        DATA(x_csrf_token_rcpt) =  http_response_rcpt->get_header_field( 'x-csrf-token' ).


        DATA(cookies_rcpt) = http_response_rcpt->get_cookies(  ).
        DATA(http_response_body_rcpt) =  http_response_rcpt->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token_rcpt )
                              ).
        LOOP AT cookies_rcpt ASSIGNING FIELD-SYMBOL(<fs_cookies_rcpt>).
          lo_web_http_client_rcpt->get_http_request(  )->set_cookie( i_name = <fs_cookies_rcpt>-name i_path = <fs_cookies_rcpt>-path i_value = <fs_cookies_rcpt>-value
                                                         i_domain = <fs_cookies_rcpt>-domain i_expires = <fs_cookies_rcpt>-expires i_secure = <fs_cookies_rcpt>-secure ).
        ENDLOOP.
        lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>get ).
        DATA(bearer_rcpt) = lo_web_http_response_rcpt->get_header_field( 'access_token' ).
        DATA(lv_response_rcpt) = lo_web_http_response_rcpt->get_text( ).
        DATA(lv_header_rcpt) = lo_web_http_response_rcpt->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response_rcpt AT ',' INTO TABLE DATA(itab_rcpt).

    LOOP AT itab_rcpt INTO DATA(ls_tab_rcpt).

      IF sy-tabix EQ 1.
        SHIFT ls_tab_rcpt BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len_rcpt) = strlen( ls_tab_rcpt ).
        w_len_rcpt = w_len_rcpt - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token_rcpt) = ls_tab_rcpt+0(w_len_rcpt).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token_rcpt INTO DATA(bearer_token_rcpt) SEPARATED BY space.

      ENDIF.

    ENDLOOP.
    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2_rcpt) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZADMISSION_FORM' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .

        "adding headers
        DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).
        lo_web_http_request2_rcpt->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token_rcpt )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
        DATA(lv_response2_rcpt) = lo_web_http_response2_rcpt->get_text( ).


        DATA lr_data_rcpt TYPE REF TO data.
        lr_data_rcpt = /ui2/cl_json=>generate(
          json = lv_response2_rcpt
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data_rcpt IS BOUND.
          ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
          __json2abap(
            EXPORTING
              ir_input_data = <data_rcpt>
            CHANGING
              cr_abap_data = rs_form_rcpt
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    TRY.
        "create http destination by url; API endpoint for API sandbox
        IF lv_location = 'KOLKATA'.
          DATA(lo_http_destination3_rcpt) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZADMISSION_FORM/templates/ZADMISSION_FORM' ).
        ELSEIF lv_location = 'SILIGURI'.
          lo_http_destination3_rcpt =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZADMISSION_FORM/templates/ZADMISSION_FORM_SILIGURI' ).
        ENDIF.
        "create HTTP client by destination
        DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .

        "adding headers
        DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).
        lo_web_http_request3_rcpt->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token_rcpt )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3_rcpt) = lo_web_http_client3_rcpt->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_rcpt).

        ENDTRY.
        DATA(lv_response3_rcpt) = lo_web_http_response3_rcpt->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    DATA lr_data2_rcpt TYPE REF TO data.
    lr_data2_rcpt = /ui2/cl_json=>generate(
      json = lv_response3_rcpt
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).
    IF lr_data2_rcpt IS BOUND.
      ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_rcpt>
          CHANGING
            cr_abap_data = rs_template_rcpt
      ).
    ENDIF.

    DATA: lo_xml_conv2 TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv2 = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION ztrans_admission_form SOURCE root = wa_adm  RESULT XML lo_xml_conv2.

    DATA(ls_output2) = lo_xml_conv2->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output2
            iv_xdp_layout   = rs_template_rcpt-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace_rcpt)
            ev_pdf          = DATA(lv_pdf_rcpt)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

    <fs_adm_pdf>-attachment = lv_pdf_rcpt.
    <fs_adm_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_adm_pdf>-adm_id '.PDF' INTO <fs_adm_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    UPDATE FIELDS (  attachment mimetype filename )
    WITH CORRESPONDING #( it_adm_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

  ENDMETHOD.

  METHOD checkduplication.

    DATA report_error LIKE LINE OF reported-zhims_i_ipd_adm.
*    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_adm.
    DATA: lv_patid TYPE zhims_i_ipd_adm-patient_id.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).


    LOOP AT entities INTO DATA(entity).
      SELECT SINGLE MAX( adm_id ) FROM zipd_adm WHERE patient_id = @entity-patient_id INTO @DATA(max_adm).
      DATA error_name TYPE sxco_ad_object_name.

      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid = @entity-patient_id
      INTO @DATA(ls_reg).

      SELECT SINGLE diswardid FROM zipd_disward
      WHERE patientid = @ls_reg-customerid
      AND admissionid = @max_adm
      INTO @DATA(lv_disward).
      SELECT SINGLE zdischargeid  FROM zipd_discharge WHERE zadmissionid = @max_adm INTO @DATA(dischargeid).
      IF max_adm IS NOT INITIAL.
        IF lv_disward IS INITIAL.

          entity-patient_id = ls_reg-customerid.
*        failed_error-%key = entity-%key.
          report_error-%element-%field-patient_id = if_abap_behv=>mk-on.

          error_name =  'Patient ID'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |PATIENT_ID| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | Already Admitted | ).
          APPEND report_error  TO reported-zhims_i_ipd_adm.
          CLEAR: report_error.
*        APPEND failed_error TO failed-zhims_i_ipd_adm.
*        CLEAR: failed_error.

        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD chargable_bed_type.
    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
      ENTITY zhims_i_ipd_adm
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    DATA: lv_charable_ratetype TYPE zchgbl_rate_typ,
          lv_charable_bedtype  TYPE zchgbl_bed_typ.

    LOOP  AT entities INTO DATA(entity).
      IF entity-alloc_bed IS NOT INITIAL .

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @entity-patient_id
        INTO @DATA(lv_loc).

        SELECT SINGLE bed_type FROM zbed_master_dtld
        WHERE bedid = @entity-alloc_bed
        AND location = @lv_loc                               "Patient Location on 15.01.26
        INTO @DATA(lv_bedtype).

        IF entity-payer IS NOT INITIAL.
          SELECT SINGLE upper( ratetype )  FROM zbed_master WHERE bedid = @entity-alloc_bed
          AND payer = @entity-payer AND uhid = @entity-payerid  INTO @DATA(lv_ratetype).
          IF lv_ratetype IS INITIAL.
            SELECT SINGLE upper( ratetype )  FROM zbed_master WHERE bedid = @entity-alloc_bed
            AND payer = @entity-payer AND uhid IS INITIAL  INTO @lv_ratetype.
          ENDIF.
        ELSE.
          SELECT SINGLE upper( ratetype )  FROM zbed_master WHERE bedid = @entity-alloc_bed
           INTO @lv_ratetype.
        ENDIF.

        IF entity-chgbl_rate_typ IS NOT INITIAL AND entity-chgbl_bed_typ IS NOT INITIAL.
          lv_charable_ratetype = entity-chgbl_rate_typ.
          lv_charable_bedtype = entity-chgbl_bed_typ.
        ELSE.
          lv_charable_ratetype = lv_ratetype.
          lv_charable_bedtype = lv_bedtype.
        ENDIF.
        MODIFY ENTITIES OF zhims_i_ipd_adm
        IN LOCAL MODE ENTITY zhims_i_ipd_adm
        UPDATE FIELDS ( chgbl_bed_typ chgbl_rate_typ ) WITH
        VALUE #( ( %key = entity-%key
                   %is_draft = entity-%is_draft
*                   chgbl_bed_typ = lv_ratetype
                   chgbl_bed_typ  = lv_charable_bedtype
                   chgbl_rate_typ = lv_charable_ratetype
                   %control = VALUE #(
                   chgbl_bed_typ  = if_abap_behv=>mk-on
                   chgbl_rate_typ = if_abap_behv=>mk-on ) ) ).

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print_striker.

    TYPES: BEGIN OF ty_xml,
             pname_txt     TYPE c LENGTH 7,
             uhid_txt      TYPE c LENGTH 5,
             date_txt      TYPE c LENGTH 7,
             age_txt       TYPE c LENGTH 4,
             sex_txt       TYPE c LENGTH 4,
             pat_full_name TYPE zipd_adm-full_name,         "1
             pat_title     TYPE zpatient_reg-ztitle,
             adm_id        TYPE zipd_adm-adm_id,
             uhid          TYPE zpatient_reg-zpatient_id,   "2
             date          TYPE zvdate,                     "3
             age           TYPE c LENGTH 30,                "4
             sex           TYPE zgender,                    "5
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
      ENTITY zhims_i_ipd_adm  ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(lt_adm_pdf)           "Admission
       FAILED DATA(lt_adm_pdf_failed).

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).

    LOOP AT lt_adm_pdf ASSIGNING FIELD-SYMBOL(<fs_adm_pdf>).

      SELECT SINGLE ztitle, zfname, zmname, zlname, zpatient_id, customerid, zgender, zdob, zage, zage_unit, zcreatedat FROM zpatient_reg
      WHERE customerid EQ @<fs_adm_pdf>-patient_id
      INTO @DATA(ls_pat_reg).
*      INTO @DATA(LV_TITLE).

      DATA: e_months TYPE i,
            e_days   TYPE i,
            e_years  TYPE i,
            e_year   TYPE string,
            e_month  TYPE string,
            e_day    TYPE string.


      DATA(obj_class) = NEW zdate_to_age(  ).

      obj_class->date_to_age( EXPORTING i_from_date = ls_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).


      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF ls_pat_reg-zdob IS INITIAL.
        SHIFT ls_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE ls_pat_reg-zage ls_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.

      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
*          CONCATENATE E_YEAR 'Years' E_MONTH 'Months' E_DAY 'Days' INTO WA_XML-AGE SEPARATED BY SPACE.
          CONCATENATE e_year 'Years' e_month 'Months' INTO wa_xml-age SEPARATED BY space.

        ENDIF.
      ENDIF.

      CONCATENATE ls_pat_reg-ztitle ls_pat_reg-zfname ls_pat_reg-zmname ls_pat_reg-zlname INTO DATA(lv_full_name) SEPARATED BY ' '.
*      APPEND LS_PAT_REG-ZCREATEDAT

*      DATA LV_ADM_DT TYPE C LENGTH 25.
*      LV_ADM_DT = <FS_ADM_PDF>-ADM_DATE.
*      SHIFT LV_ADM_DT LEFT DELETING LEADING SPACE.
      wa_xml-pname_txt      = 'P/Name:'.
      wa_xml-pat_full_name  = lv_full_name.
      wa_xml-uhid_txt       = 'UHID:'.
      wa_xml-uhid           = ls_pat_reg-customerid.
      wa_xml-date_txt       = 'D/O/A'.                       "Date Of Admission
      wa_xml-date           = <fs_adm_pdf>-adm_date.
*      WA_XML-DATE = SUBSTRING( VAL = LV_ADM_DT OFF = 0 LEN = 8 ).
      wa_xml-age_txt        = 'Age:'.
      wa_xml-sex_txt        = 'Sex:'.
      wa_xml-sex            = ls_pat_reg-zgender.
*      wa_xml-adm_id         = <fs_reg_pdf>-adm_id.
*      WA_XML-PAT_TITLE      = LV_PAT_REG-ZTITLE.

*      WA_XML-PAT_FULL_NAME  = <FS_reg_PDF>-FULL_NAME.
*      WA_XML-ADM_ID         = <FS_ADM_PDF>-ADM_ID.
*      WA_XML-PAT_TITLE      = LV_TITLE.

*      CLEAR LV_TITLE.

    ENDLOOP.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ).

    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

*    CALL TRANSFORMATION ZYIPD_ADMISSION_STRIKER SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV.
    CALL TRANSFORMATION zyreg_striker SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code) = http_response->get_status( ).
        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


        DATA(cookies) = http_response->get_cookies(  ).
        DATA(http_response_body) =  http_response->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token )
                              ).
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
        ENDLOOP.
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
        DATA(lv_response) = lo_web_http_response->get_text( ).
        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response AT ',' INTO TABLE DATA(itab).

    LOOP AT itab INTO DATA(ls_tab).

      IF sy-tabix EQ 1.
        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION2) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_ADMISSION_STRIKER' ).

        DATA(lo_http_destination2) =
        cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZSTRIKER' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

        "adding headers
        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
        lo_web_http_request2->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error.
            "handle exception
        ENDTRY.
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data TYPE REF TO data.
        lr_data = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data IS BOUND.
          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
          __json2abap(
            EXPORTING
              ir_input_data = <data>
            CHANGING
              cr_abap_data = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION3) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_ADMISSION_STRIKER/templates/ZYIPD_ADMISSION_STRIKER' ).

        DATA(lo_http_destination3) =
                     cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZSTRIKER/templates/ZSTRIKER' ).

        "create HTTP client by destination
        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

        "adding headers
        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
        lo_web_http_request3->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

*        TRY.
*            LO_WEB_HTTP_REQUEST3->SET_TEXT(
*'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_ADMISSION_STRIKER/ZYIPD_ADMISSION_STRIKER"}' ).
*          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).
*
*        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    DATA lr_data2 TYPE REF TO data.
    lr_data2 = /ui2/cl_json=>generate(
  json = lv_response3
  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
).
    IF lr_data2 IS BOUND.
      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_opd>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.

**********************************************************************

**********************************************************************
    DATA(ls_output) = lo_xml_conv->get_output(  ).
    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output
            iv_xdp_layout   = rs_template-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

    <fs_adm_pdf>-striker_attachment = lv_pdf.
    <fs_adm_pdf>-striker_mimetype = 'APPLICATION/PDF'.

    CONCATENATE 'Striker_'  <fs_adm_pdf>-adm_id '.PDF' INTO <fs_adm_pdf>-striker_filename.

    MODIFY ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    UPDATE FIELDS ( striker_attachment striker_mimetype striker_filename )
    WITH CORRESPONDING #( lt_adm_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

*    TYPES: BEGIN OF TY_XML,
*             PAT_FULL_NAME TYPE ZIPD_ADM-FULL_NAME,
*             PAT_TITLE     TYPE ZPATIENT_REG-ZTITLE,
*             ADM_ID        TYPE ZIPD_ADM-ADM_ID,
*           END OF TY_XML.
*
*    DATA: IT_XML TYPE STANDARD TABLE OF TY_XML,
*          WA_XML TYPE TY_XML.
*
*    TYPES :
*      BEGIN OF TY_SCHEMA_BODY,
*        XSD_SCHEMA  TYPE XSTRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY,
*      BEGIN OF TY_SCHEMA_BODY_IN,
*        XSD_SCHEMA  TYPE STRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY_IN,
*      BEGIN OF TY_TEMPLATE_BODY,
*        XDP_TEMPLATE        TYPE XSTRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY,
*      BEGIN OF TY_TEMPLATE_BODY_IN,
*        XDP_TEMPLATE        TYPE STRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY_IN,
*      TT_TEMPLATES TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
*      BEGIN OF TY_FORM_BODY,
*        FORM_NAME   TYPE C LENGTH 30,
*        DESCRIPTION TYPE C LENGTH 280,
*        NOTE        TYPE C LENGTH 30,
*      END OF TY_FORM_BODY,
*      TT_FORMS TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
*      BEGIN OF TY_VERSION_HISTORY,
*        VERSION_OBJECT_ID      TYPE STRING,
*        VERSION_NUMBER         TYPE STRING,
*        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
*        LAST_MODIFICATION_DATE TYPE STRING,
*      END OF TY_VERSION_HISTORY,
*      TT_VERSIONS TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.
*
*    DATA: RS_FORM TYPE TY_FORM_BODY.
*    DATA: RS_FORM_RCPT TYPE TY_FORM_BODY.
*    DATA: RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
*    DATA: RS_TEMPLATE_RCPT TYPE TY_TEMPLATE_BODY.
*
*    READ ENTITIES OF ZHIMS_I_IPD_ADM IN LOCAL MODE
*      ENTITY ZHIMS_I_IPD_ADM  ALL FIELDS WITH
*       CORRESPONDING #( KEYS )
*      RESULT DATA(LT_ADM_PDF)           "Admission
*       FAILED DATA(LT_ADM_PDF_FAILED).
*
*    LOOP AT LT_ADM_PDF ASSIGNING FIELD-SYMBOL(<FS_ADM_PDF>).
*
*      SELECT SINGLE ZTITLE, ZFNAME, ZMNAME, ZLNAME, ZPATIENT_ID, CUSTOMERID FROM ZPATIENT_REG
*      WHERE CUSTOMERID EQ @<FS_ADM_PDF>-PATIENT_ID
*      INTO @DATA(LV_PAT_REG).
**      INTO @DATA(LV_TITLE).
*
*      CONCATENATE LV_PAT_REG-ZFNAME LV_PAT_REG-ZMNAME LV_PAT_REG-ZLNAME INTO DATA(LV_FULL_NAME) SEPARATED BY ' '.
*
*      WA_XML-PAT_FULL_NAME  = LV_FULL_NAME.
*      WA_XML-ADM_ID         = <FS_ADM_PDF>-ADM_ID.
*      WA_XML-PAT_TITLE      = LV_PAT_REG-ZTITLE.
*
**      WA_XML-PAT_FULL_NAME  = <FS_ADM_PDF>-FULL_NAME.
**      WA_XML-ADM_ID         = <FS_ADM_PDF>-ADM_ID.
**      WA_XML-PAT_TITLE      = LV_TITLE.
*
**      CLEAR LV_TITLE.
*
*    ENDLOOP.
*
*    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
*    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
*    DATA(DEMO_MODE) = ABAP_FALSE.
*
*    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
*    DATA TPUSER TYPE STRING.
*    DATA TPPASSWORD TYPE STRING.
*
*    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
*                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
*                                  ).
*
*    DATA: LO_XML_CONV TYPE REF TO CL_SXML_STRING_WRITER.
*
*    LO_XML_CONV = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
*
*    CALL TRANSFORMATION ZYIPD_ADMISSION_STRIKER SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'token_type' VALUE = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*
*        DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
*        DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
*        DATA(X_CSRF_TOKEN) =  HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).
*
*
*        DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES(  ).
*        DATA(HTTP_RESPONSE_BODY) =  HTTP_RESPONSE->GET_TEXT( ).
*
*        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                              ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN )
*                              ).
*        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES_IPD>).
*          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_IPD>-NAME I_PATH = <FS_COOKIES_IPD>-PATH I_VALUE = <FS_COOKIES_IPD>-VALUE
*                                                         I_DOMAIN = <FS_COOKIES_IPD>-DOMAIN I_EXPIRES = <FS_COOKIES_IPD>-EXPIRES I_SECURE = <FS_COOKIES_IPD>-SECURE ).
*        ENDLOOP.
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*        "set request method and execute request
*        DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*        DATA(BEARER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( 'access_token' ).
*        DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
*        DATA(LV_HEADER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( I_NAME = 'access_token' ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).
*
*    LOOP AT ITAB INTO DATA(LS_TAB).
*
*      IF SY-TABIX EQ 1.
*        SHIFT LS_TAB BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(W_LEN) = STRLEN( LS_TAB ).
*        W_LEN = W_LEN - 1.
**        subtract 1 from W_LEN.
*        DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.
*
*      ENDIF.
*
*    ENDLOOP.
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION2) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_ADMISSION_STRIKER' ).
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR.
*            "handle exception
*        ENDTRY.
*        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).
*
*
*        DATA LR_DATA TYPE REF TO DATA.
*        LR_DATA = /UI2/CL_JSON=>GENERATE(
*          JSON = LV_RESPONSE2
*          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*        ).
*        IF LR_DATA IS BOUND.
*          ASSIGN LR_DATA->* TO FIELD-SYMBOL(<DATA>).
*          __JSON2ABAP(
*            EXPORTING
*              IR_INPUT_DATA = <DATA>
*            CHANGING
*              CR_ABAP_DATA = RS_FORM
*          ).
*
*        ENDIF.
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*
*    ENDTRY.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION3) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_ADMISSION_STRIKER/templates/ZYIPD_ADMISSION_STRIKER' ).
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST3) = LO_WEB_HTTP_CLIENT3->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST3->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'Content-Type' VALUE = 'application/json' )
*         ) ).
*
**        TRY.
**            LO_WEB_HTTP_REQUEST3->SET_TEXT(
**'{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_ADMISSION_STRIKER/ZYIPD_ADMISSION_STRIKER"}' ).
**          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).
**
**        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT).
*
*        ENDTRY.
*        DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*
*    DATA LR_DATA2 TYPE REF TO DATA.
*    LR_DATA2 = /UI2/CL_JSON=>GENERATE(
*  JSON = LV_RESPONSE3
*  PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*    IF LR_DATA2 IS BOUND.
*      ASSIGN LR_DATA2->* TO FIELD-SYMBOL(<DATA2_OPD>).
*      __JSON2ABAP(
*          EXPORTING
*            IR_INPUT_DATA = <DATA2_OPD>
*          CHANGING
*            CR_ABAP_DATA = RS_TEMPLATE
*      ).
*    ENDIF.
*
***********************************************************************
*
***********************************************************************
*    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT(  ).
*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_PDF(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
**            iv_pq_name      = 'PRINT_QUEUE'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            EV_TRACE_STRING = DATA(LV_TRACE)
*            EV_PDF          = DATA(LV_PDF)
*        ).
*
*      CATCH CX_FP_ADS_UTIL.
*        "handle exception
*    ENDTRY.
*
*    <FS_ADM_PDF>-STRIKER_ATTACHMENT = LV_PDF.
*    <FS_ADM_PDF>-STRIKER_MIMETYPE = 'APPLICATION/PDF'.
*
*    CONCATENATE 'Striker_'  <FS_ADM_PDF>-ADM_ID '.PDF' INTO <FS_ADM_PDF>-STRIKER_FILENAME.
*
*    MODIFY ENTITIES OF ZHIMS_I_IPD_ADM IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_ADM
*    UPDATE FIELDS ( STRIKER_ATTACHMENT STRIKER_MIMETYPE STRIKER_FILENAME )
*    WITH CORRESPONDING #( LT_ADM_PDF )
*    REPORTED DATA(REPORT_PDF)
*    FAILED DATA(FAILED_PDF).

  ENDMETHOD.

  METHOD createbed.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_adm.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_adm.
    DATA: lv_patid TYPE zhims_i_ipd_adm-patient_id.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).
      IF entity-alloc_bed IS NOT INITIAL.
*        IF entity-payerid IS NOT INITIAL.
        SELECT SINGLE * FROM zbed_master WHERE payer = @entity-payer
        AND uhid = @entity-payerid
        AND bedid = @entity-alloc_bed INTO @DATA(ls_bed).
        IF ls_bed IS INITIAL.
          SELECT SINGLE * FROM zbed_master WHERE payer = @entity-payer
          AND uhid IS INITIAL
          AND bedid = @entity-alloc_bed INTO @ls_bed.
        ENDIF.
*        ENDIF.
      ENDIF.
*      DATA error_name TYPE sxco_ad_object_name.

      IF ls_bed-rate IS INITIAL.

*          entity-patient_id = ls_reg-customerid.
        failed_error-%key = entity-%key.
        report_error-%element-%field-patient_id = if_abap_behv=>mk-on.
        DATA: error_msg TYPE string.
        error_msg =  |Rate of bed no: { entity-alloc_bed } is not maintained|.

        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = error_msg ).
        APPEND report_error  TO reported-zhims_i_ipd_adm.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_ipd_adm.
        CLEAR: failed_error.


      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD val_effectdate.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_adm.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_adm.
    DATA: lv_patid TYPE zhims_i_ipd_adm-patient_id.

    READ ENTITIES OF zhims_i_ipd_adm IN LOCAL MODE
    ENTITY zhims_i_ipd_adm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    IF entities IS NOT INITIAL .
      DATA(entity) = entities[ 1 ].
      IF entity-eff_date IS NOT INITIAL.

        SELECT SINGLE * FROM zipd_adm_pack_hd WHERE adm_id = @entity-adm_id
        INTO @DATA(ls_adm_pack).
        IF ls_adm_pack IS NOT INITIAL.
          failed_error-%key = entity-%key.
          report_error-%element-%field-eff_date = if_abap_behv=>mk-on.
          DATA: error_msg2 TYPE string.
          error_msg2 =  |{ ls_adm_pack-admpack }|.

          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = error_msg2 ).
          APPEND report_error  TO reported-zhims_i_ipd_adm.
          CLEAR: report_error.

          failed_error-%key = entity-%key.
          report_error-%element-%field-eff_date = if_abap_behv=>mk-on.
          DATA: error_msg TYPE string.
          error_msg =  |Delete Admission Package: |.

          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = error_msg ).
          APPEND report_error  TO reported-zhims_i_ipd_adm.
          CLEAR: report_error.


          APPEND failed_error TO failed-zhims_i_ipd_adm.
          CLEAR: failed_error.
        ENDIF.

      ENDIF.

    ENDIF.
  ENDMETHOD.


  METHOD send_sms.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Commented Out due to business dependency
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    " 1. Read the newly saved IPD Admission records
*    READ ENTITIES OF ZHIMS_I_IPD_ADM IN LOCAL MODE
*         ENTITY ZHIMS_I_IPD_ADM ALL FIELDS WITH CORRESPONDING #( KEYS )
*         RESULT DATA(LT_ADMISSION).
*
*    DATA(LO_SMS_SERVICE) = NEW ZCL_SMS_SERVICE( ).
*
*    LOOP AT LT_ADMISSION INTO DATA(LS_ADM).
*
*      " 2. Fetch Patient details from Registration Table
*      SELECT SINGLE ZFNAME, ZMNAME, ZLNAME, ZMOB
*             FROM ZPATIENT_REG
*             WHERE CUSTOMERID = @LS_ADM-PATIENT_ID
*             INTO (@DATA(LV_FNAME), @DATA(LV_MNAME), @DATA(LV_LNAME), @DATA(LV_MOB)).
*
*      DATA(LV_PATIENT_NAME) = |{ LV_FNAME } { LV_MNAME } { LV_LNAME }|.
*      CONDENSE LV_PATIENT_NAME. " Removes extra spaces if middle name is blank
*
*      " 3. Build the DLT Approved Message
*      DATA(LV_MESSAGE) = LO_SMS_SERVICE->BUILD_MESSAGE_ADM(
*          IV_EVENT     = ZCL_SMS_SERVICE=>GC_EVENT_ADMISSION
*          IV_PAT_NAME  = LV_PATIENT_NAME
*          IV_PAT_BEDID = LS_ADM-ALLOC_BED
*          IV_CHANGABLE_BEDID = ''
*          IV_UNDER_DOC = LS_ADM-ADM_UNDER
*      ).
*
*      " 4. Prepare the Queue Structure
*      DATA(LS_SMS) = VALUE ZCL_SMS_SERVICE=>TY_SMS(
*          PATIENT_ID = LS_ADM-PATIENT_ID
*          ADM_ID     = LS_ADM-ADM_ID
*          ZMOB       = LV_MOB
*          MESSAGE    = LV_MESSAGE
*      ).
*
*      " 5. Enqueue it to static memory (Waits for final commit)
*      LO_SMS_SERVICE->ENQUEUE_SMS(
*          IS_SMS   = LS_SMS
*          IV_EVENT = ZCL_SMS_SERVICE=>GC_EVENT_ADMISSION
*      ).
*
*    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
