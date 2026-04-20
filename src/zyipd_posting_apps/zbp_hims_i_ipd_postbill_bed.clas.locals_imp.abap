CLASS lsc_zhims_i_ipd_postbill_bed DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_postbill_bed IMPLEMENTATION.

  METHOD save_modified.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_bed_it DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS calnetamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~calnetamount.

    METHODS calnoofdays FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~calnoofdays.

    METHODS setpresentbed FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~setpresentbed.

    METHODS calnet FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~calnet.
    METHODS setsystemtime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~setsystemtime.

    METHODS setratetype FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~setratetype.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_postbill_bed_item~mandatory_field.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_bed_it IMPLEMENTATION.

  METHOD calnetamount.
    MODIFY ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
        ENTITY zhims_i_ipd_postbill_bed

        EXECUTE recalnetamount
        FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD calnoofdays.
    DATA: noofdays  TYPE zhims_i_ipd_postbill_bed_item-noofdays,
          bedamount TYPE zhims_i_ipd_postbill_bed_item-rate.
*****************************For Gst*****************************************
    DATA : gst_bedid TYPE zbed_id,
           gst_admid TYPE zadm_id,
           bedrate   TYPE zamount.
    DATA(obj_gst) = NEW zcl_bed_gst_handler(  ).
******************************************************************************
    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
  ENTITY zhims_i_ipd_postbill_bed ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(lt_parent)
  ENTITY zhims_i_ipd_postbill_bed BY \_child ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(lt_child).
    SORT lt_child BY slno.


    LOOP AT lt_child INTO DATA(ls_child).
      IF  ls_child-todt IS NOT INITIAL.
        SELECT SINGLE payer FROM zipd_adm WHERE adm_id = @ls_child-admid INTO @DATA(adm_payer).
        SELECT SINGLE payeruhid FROM zipd_adm WHERE adm_id = @ls_child-admid INTO @DATA(adm_payername).
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @ls_child-patientid INTO @DATA(lv_loc).

*****************************************changed By anannya for rate*********************************************
        SELECT SINGLE payerid FROM zipd_adm WHERE adm_id = @ls_child-admid INTO @DATA(adm_payeruhid).
*****************************************************************************************************************
*        SELECT SINGLE * FROM zi_payer_rate_hd WHERE  payer = @adm_payer
*        AND name = @adm_payername
*        INTO @DATA(payer_hd).
*        SELECT SINGLE rate FROM zbed_master WHERE bedid = @ls_child-presentbedid AND payer = @payer_hd-payer
*        AND uhid = @payer_hd-uhid
*        INTO @DATA(bedrate).
*****************************************************************************************************************
***********************************GST calculation.done By Anannya Halder 17.04.2025 **********************************************
        gst_bedid  = ls_child-presentbedid.
        gst_admid  = ls_child-admid.
        TRY.
            DATA(bed_gst_amount) = obj_gst->gst_handler( bedid = gst_bedid
                                                         admid = gst_admid ).
          CATCH cx_static_check.
        ENDTRY.
        SELECT SINGLE rate FROM zbed_master
           WHERE payer = @adm_payer
           AND uhid = @adm_payeruhid
           AND bedid = @ls_child-presentbedid
           AND ratetype = @ls_child-preratetyp           "Changed By Sudipta For Rate Type
           AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
           AND validto >= @ls_child-fromdt
           AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
           INTO @DATA(bedratestr).

        IF bedratestr IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
                   WHERE payer = @adm_payer
                   AND uhid IS INITIAL
                   AND bedid = @ls_child-presentbedid
                   AND ratetype = @ls_child-preratetyp           "Changed By Sudipta For Rate Type
                   AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
                   AND validto >= @ls_child-fromdt
                   AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
                   INTO @bedratestr.
        ENDIF.
        """""""""Changed by Sudipta for Rate type""""""""""
        IF bedratestr IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
                   WHERE payer = @adm_payer
                   AND uhid = @adm_payeruhid
*                   AND bedid = @ls_child-presentbedid
                   AND ratetype = @ls_child-preratetyp
                   AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
                   AND validto >= @ls_child-fromdt
                   AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
                   INTO @bedratestr.
        ENDIF.

        IF bedratestr IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
                   WHERE payer = @adm_payer
                   AND uhid IS INITIAL
*                   AND bedid = @ls_child-presentbedid
                   AND ratetype = @ls_child-preratetyp
                   AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
                   AND validto >= @ls_child-fromdt
                   AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
                   INTO @bedratestr.
        ENDIF.

*        IF bed_gst_amount IS NOT INITIAL.
*          bedrate = bedratestr + bed_gst_amount.
*        ELSE.
        bedrate = bedratestr.
*        ENDIF.
****************************************************Change End***************************************************
        IF ls_child-fromdt = ls_child-todt.
          noofdays = 1.
        ELSE.
          noofdays = ls_child-todt - ls_child-fromdt.
        ENDIF.

        bedamount = noofdays * bedrate.

        MODIFY ENTITY IN LOCAL MODE
         zhims_i_ipd_postbill_bed_item
        UPDATE
        FIELDS ( noofdays rate charge cukyfield ) WITH
          VALUE #( (

                        %key = ls_child-%key
                        %is_draft = ls_child-%is_draft
                         noofdays = noofdays
                         charge = bedrate
                         rate     = bedamount
                         cukyfield = 'INR'
                        %control = VALUE #(
                        charge    = if_abap_behv=>mk-on
                        noofdays  = if_abap_behv=>mk-on
                        rate      = if_abap_behv=>mk-on
                        cukyfield      = if_abap_behv=>mk-on
                       ) ) ).
        CLEAR : bedrate,
        bedratestr. "Changed By Anannya 11.04.2025

      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD setpresentbed.
    DATA: total_row TYPE i.
    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_bed ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_parent)
    ENTITY zhims_i_ipd_postbill_bed BY \_child ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_child).
    SORT lt_child BY slno.
    total_row = lines( lt_child ).

    DATA(sysdate) = cl_abap_context_info=>get_system_date( ).

*************************************************************************
*  IF lt_child[ total_row - 1 ]-todt IS INITIAL AND  total_row GT 1.
*    MODIFY ENTITY IN LOCAL MODE
*        ZHIMS_I_IPD_POSTBILL_BED_ITEM
*       UPDATE
*       FIELDS ( todt ) WITH
*         VALUE #( (
*
*                       %key         = lt_child[ total_row - 1 ]-%key
*                       %is_draft    = lt_child[ total_row - 1 ]-%is_draft
*                       todt         = sysdate
*                    %control = VALUE #(
*                       fromdt       = if_abap_behv=>mk-on
*                       presentbed   =  if_abap_behv=>mk-on
*                       presentbedid =  if_abap_behv=>mk-on
*
*                      ) ) ).
*  ENDIF.
*********************************************************************************
    LOOP AT lt_parent INTO DATA(ls_parent).
      LOOP AT lt_child INTO DATA(ls_child).
        IF total_row = 2 AND ls_child-slno NE 3301. " Commented By Rajib on 06-02-2025

          ls_child-presentbedid = ls_parent-bedid.
          ls_child-presentbed = ls_parent-bedtype.
          ls_child-preratetyp = ls_parent-ratetyp.
          ls_child-fromdt = ls_parent-effdate.  " Commented By Rajib on 07--02-2025
          IF ls_child-todt IS INITIAL.
            ls_child-todt = sysdate.
          ENDIF.
          MODIFY lt_child FROM ls_child.
          CLEAR: ls_child.
        ELSEIF total_row GT 2 AND ls_child-changablebedid IS INITIAL. " AND ls_child-SlNo NE 1 . // commented by Rajib 06-02-2025
*          IF total_row = 2.
*          ENDIF.
          """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          " Bed transfer on same day latest bed should be considered
          " if child[row - 1]-todt = child[row ]-todt
          """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          ls_child-presentbedid = lt_child[  total_row - 1  ]-changablebedid.
          ls_child-presentbed = lt_child[ total_row - 1 ]-changablebed.
          ls_child-preratetyp = lt_child[ total_row - 1 ]-chgblratetyp.

          ls_child-fromdt = lt_child[ total_row - 1 ]-todt.
          IF ls_child-todt IS INITIAL.
            ls_child-todt = sysdate.
          ENDIF.
          IF ls_child-todt = lt_child[ total_row - 1 ]-todt.
            ls_child-fromdt = lt_child[ total_row - 1 ]-fromdt.
            ls_child-noofdays = lt_child[ total_row - 1 ]-noofdays.
          ENDIF.
*          APPEND ls_child TO lt_child.
          MODIFY lt_child FROM ls_child.
          CLEAR: ls_child.
        ENDIF.



        "**************Commented by Rajib 13-03-2025
*                  IF ls_child-presentbedid IS NOT INITIAL.
*          MODIFY ENTITY IN LOCAL MODE
*          ZHIMS_I_IPD_POSTBILL_BED_ITEM
*         UPDATE
*         FIELDS ( presentbed presentbedid fromdt todt ) WITH
*           VALUE #( (
*
*                         %key         = ls_child-%key
*                         %is_draft    = ls_child-%is_draft
*                         fromdt       = ls_child-fromdt
*                         todt         = ls_child-todt
*                         presentbed   = ls_child-presentbed
*                         presentbedid = ls_child-presentbedid
*                      %control = VALUE #(
*                         todt         = if_abap_behv=>mk-on
*                         fromdt       = if_abap_behv=>mk-on
*                         presentbed   =  if_abap_behv=>mk-on
*                         presentbedid =  if_abap_behv=>mk-on
*
*                        ) ) ).
*        ENDIF.


      ENDLOOP.
*      delete lt_child
      total_row = lines( lt_child ).
      DATA(initial_row) = CONV i( '1' ).
      LOOP AT lt_child ASSIGNING FIELD-SYMBOL(<ls_child>).
        IF initial_row < total_row AND lt_child[ initial_row ]-todt = lt_child[ initial_row + 1 ]-todt
        AND <ls_child>-slno <> 3301.
          <ls_child>-noofdays = 0.
*          <ls_child>-Rate = 0.
        ENDIF.
        initial_row += 1.
      ENDLOOP.
      CLEAR: ls_child.
      LOOP AT lt_child INTO ls_child WHERE presentbedid IS NOT INITIAL.
        MODIFY ENTITY IN LOCAL MODE
          zhims_i_ipd_postbill_bed_item
          UPDATE
          FIELDS ( presentbed presentbedid preratetyp fromdt todt noofdays ) WITH
           VALUE #(  (

                 %key         = ls_child-%key
                 %is_draft    = ls_child-%is_draft
                 fromdt       = ls_child-fromdt
                 todt         = ls_child-todt
                 presentbed   = ls_child-presentbed
                 presentbedid = ls_child-presentbedid
                 preratetyp   = ls_child-preratetyp
                 noofdays     = ls_child-noofdays
              %control = VALUE #(
                 todt         = if_abap_behv=>mk-on
                 fromdt       = if_abap_behv=>mk-on
                 presentbed   = if_abap_behv=>mk-on
                 presentbedid = if_abap_behv=>mk-on
                 preratetyp = if_abap_behv=>mk-on
                 noofdays     = if_abap_behv=>mk-on

                ) ) ).
      ENDLOOP.
      " Modify child with table lt_child


    ENDLOOP.


  ENDMETHOD.
  METHOD calnet.

    MODIFY ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_bed

      EXECUTE recalnetamount
      FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD setsystemtime.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_postbill_bed,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_postbill_bed,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_postbill_bed.
    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Current time
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    GET TIME STAMP  FIELD  DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(valid_date) TIME DATA(valid_time).

    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_bed BY \_child  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_item)
    FAILED DATA(it_item_failed).
    LOOP AT it_item INTO DATA(ls_item) WHERE efftime IS INITIAL.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_postbill_bed_item
       UPDATE FIELDS ( efftime )
         WITH VALUE #(
                     ( %key = ls_item-%key
                       %is_draft = ls_item-%is_draft
                       efftime = valid_time
                       %control = VALUE #(
                       efftime        = if_abap_behv=>mk-on
                     ) ) )
          MAPPED mapped_resp
          FAILED failed_resp
          REPORTED  reported_resp.
    ENDLOOP.

  ENDMETHOD.

  METHOD setratetype.
    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_bed_item ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).
      IF entity-changablebedid IS NOT INITIAL.

        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @entity-admid
        INTO @DATA(ls_adm_payer).

        IF ls_adm_payer-payer IS NOT INITIAL.
          SELECT SINGLE upper( ratetype ) FROM zbed_master
          WHERE bedid = @entity-changablebedid
          AND payer = @ls_adm_payer-payer
          AND uhid = @ls_adm_payer-payerid
          INTO @DATA(lv_ratetype).

          IF lv_ratetype IS INITIAL.
            SELECT SINGLE upper( ratetype ) FROM zbed_master
            WHERE bedid = @entity-changablebedid
            AND payer = @ls_adm_payer-payer
            AND uhid IS INITIAL
            INTO @lv_ratetype.
          ENDIF.
        ELSE.
          SELECT SINGLE upper( ratetype ) FROM zbed_master WHERE bedid = @entity-changablebedid
           INTO @lv_ratetype.
        ENDIF.
        MODIFY ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
        ENTITY zhims_i_ipd_postbill_bed_item
        UPDATE FIELDS ( chgblratetyp ) WITH
        VALUE #( ( %key = entity-%key
                   %is_draft = entity-%is_draft
                   chgblratetyp = lv_ratetype

                   %control-chgblratetyp = if_abap_behv=>mk-on   ) ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_postbill_bed_item.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_postbill_bed_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_bed_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_postbill_bed_item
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_postbill_bed_item.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_postbill_bed_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_bed DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_postbill_bed RESULT result.
*    METHODS setdatetime FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR ZHIMS_I_IPD_POSTBILL_BED~setdatetime.
    METHODS recalnetamount FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_postbill_bed~recalnetamount.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_postbill_bed RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_postbill_bed RESULT result.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_postbill_bed\_child.

ENDCLASS.

CLASS lhc_zhims_i_ipd_postbill_bed IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

*  METHOD setdatetime.

*    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
*    TRY.
*        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
*      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
*        "handle exception
*    ENDTRY.
*    GET TIME STAMP FIELD DATA(SYSTIME).
*    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
*
*
*    READ ENTITIES OF ZHIMS_I_IPD_POSTBILL_BED IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTBILL_BED  ALL FIELDS WITH
*     CORRESPONDING #( KEYS )
*    RESULT DATA(IPD_BED)
*     FAILED DATA(BED_FAILED).
*
*    MODIFY ENTITIES OF ZHIMS_I_IPD_POSTBILL_BED IN LOCAL MODE
*   ENTITY ZHIMS_I_IPD_POSTBILL_BED
*   UPDATE
*   FIELDS ( BDATE BTIME EFFDATE EFFTIME ) WITH
*     VALUE #( FOR BED IN IPD_BED (
*
*                   %KEY = BED-%KEY
*                   PATIENTID = BED-PATIENTID
*                   ADMID = BED-ADMID
*                   BDATE = SYS_DATE
*                   BTIME = SYSTIME_LOCAL
*                   EFFDATE = SYS_DATE
*                   EFFTIME = SYSTIME_LOCAL
*                %CONTROL = VALUE #(
*
*                   BDATE            = IF_ABAP_BEHV=>MK-ON
*                   BTIME            = IF_ABAP_BEHV=>MK-ON
*                   EFFDATE        = IF_ABAP_BEHV=>MK-ON
*                   EFFTIME      = IF_ABAP_BEHV=>MK-ON
*                  ) ) )
*
*     MAPPED DATA(MAPPED_RESP)
*     FAILED DATA(FAILED_RESP)
*     REPORTED  DATA(REPORTED_RESP).

*  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT slno , patientid, admid FROM zipd_bed_itm_pdt
      FOR ALL ENTRIES IN @entities
      WHERE patientid = @entities-patientid
      AND admid = @entities-admid
       INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patientid
    AND admid = @ls_final_key-admid
    AND slno NE 999
       INTO @DATA(lv_itemno).



      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-slno = lv_itemno.
        ls_item-admid = ls_final_key-admid.
        ls_item-patientid = ls_final_key-patientid.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key ) TO mapped-zhims_i_ipd_postbill_bed_item.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD recalnetamount.
    TYPES: BEGIN OF ty_total,
             slno     TYPE zhims_i_ipd_postbill_bed_item-slno,
             date     TYPE zhims_i_ipd_postbill_bed-effdate,
             netprice TYPE zhims_i_ipd_postbill_bed-bednetamount,
             cuky     TYPE zhims_i_ipd_postbill_bed-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total,
          lt_final TYPE TABLE OF ty_total.
    DATA: lv_net  TYPE   zhims_i_ipd_postbill_bed-bednetamount,
          lv_netf TYPE   zhims_i_ipd_postbill_bed-bednetamount,
          lv_neth TYPE   zhims_i_ipd_postbill_bed-bednetamount.
    DATA: lv_rate_item TYPE   zhims_i_ipd_postbill_bed-bednetamount.
    DATA: it_item2 TYPE TABLE OF zhims_i_ipd_postbill_bed_item.

    READ ENTITY IN LOCAL MODE zhims_i_ipd_postbill_bed ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_header).

    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_postbill_bed BY \_child  ALL FIELDS WITH
    CORRESPONDING #( it_header ) RESULT DATA(it_item).
    MOVE-CORRESPONDING it_item TO it_item2.
    DATA(total_rows) = lines( it_item ).
    SORT it_item2 BY slno.

    LOOP AT it_header ASSIGNING FIELD-SYMBOL(<wa_header>).


      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>) USING KEY entity
       WHERE admid = <wa_header>-admid
       AND patientid = <wa_header>-patientid
       AND todt IS NOT INITIAL.

        APPEND VALUE #( slno = <wa_item>-slno date = <wa_item>-todt
                        netprice = <wa_item>-rate
                        cuky = 'INR'  )
            TO lt_total .

      ENDLOOP.
      MOVE-CORRESPONDING lt_total TO lt_final.
      DELETE lt_final WHERE slno = '3301'.
      LOOP AT lt_total INTO DATA(ls_total).
        SELECT FROM @lt_final AS item FIELDS MAX( slno )   WHERE date = @ls_total-date
             INTO @DATA(max_slno).

        IF ls_total-slno = max_slno AND ls_total-date = ls_total-date.
          lv_net += ls_total-netprice.
        ENDIF.
        <wa_header>-cukyfield = 'INR'.
      ENDLOOP.

      <wa_header>-bednetamount = lv_net.

    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
      ENTITY zhims_i_ipd_postbill_bed
      UPDATE FIELDS ( bednetamount  cukyfield )
      WITH CORRESPONDING #( it_header ).

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_ipd_postbill_bed IN LOCAL MODE
            ENTITY zhims_i_ipd_postbill_bed_item ALL FIELDS

            WITH CORRESPONDING #( keys )
            RESULT DATA(lt_ipd_bed).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.
