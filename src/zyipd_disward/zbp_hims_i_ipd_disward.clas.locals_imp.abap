CLASS lsc_zhims_i_ipd_disward DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_disward IMPLEMENTATION.

  METHOD save_modified.
    "------------------------------------------Bed Status Change----------------Date : 09-01-2026--------------------------------------
    DATA(obj_bed) = NEW zcl_bed_master_api_handler( ).
    DATA: ls_bed TYPE zbed_master_dtld.

    " Get Availability Constants
    SELECT FROM zvh_bed_availability FIELDS value_position, value_low INTO TABLE @DATA(lt_availability).
    SORT lt_availability BY value_position.
    DATA(lv_avl)  = lt_availability[ 1 ]-value_low. " Available
    DATA(lv_occu) = lt_availability[ 3 ]-value_low. " Occupied

    " --- 1. Handle Creation (Discharge Created -> Bed becomes Available) ---
    IF create-zhims_i_ipd_disward IS NOT INITIAL.

      " Read the newly created entities to get details
      READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
        ENTITY zhims_i_ipd_disward ALL FIELDS WITH CORRESPONDING #( create-zhims_i_ipd_disward )
        RESULT DATA(lt_created_discharges).

      LOOP AT lt_created_discharges INTO DATA(ls_discharge).
        SELECT SINGLE zloc_detl FROM zpatient_reg WHERE customerid = @ls_discharge-patientid INTO @DATA(lv_location).
        SELECT SINGLE zeffectdt FROM zipd_discharge WHERE zpatientid = @ls_discharge-patientid
                                                      AND zadmissionid = @ls_discharge-admissionid
                                                      INTO @DATA(discharge_date).
        IF discharge_date IS INITIAL.
          discharge_date = ls_discharge-zdate.
        ENDIF.

        SELECT MAX( sl_no ) FROM zipd_bed_item WHERE adm_id = @ls_discharge-admissionid
                                                 AND patient_id = @ls_discharge-patientid
                                                 AND sl_no NE 3301 INTO @DATA(max_slno).
        DATA lv_bed_id TYPE zbed_id.

        IF max_slno IS NOT INITIAL.
          SELECT SINGLE presentbedid FROM zipd_bed_item WHERE adm_id = @ls_discharge-admissionid
                                                          AND sl_no = @max_slno
                                                          AND todt = @discharge_date
                                                          INTO @DATA(chang_bed_id).
          lv_bed_id = chang_bed_id.
        ELSE.
          SELECT SINGLE alloc_bed FROM zipd_adm WHERE adm_id = @ls_discharge-admissionid INTO @lv_bed_id.
        ENDIF.

        DATA: lt_mis_ward TYPE STANDARD TABLE OF zmis_ward_bed_occupency,
              ls_mis_ward TYPE zmis_ward_bed_occupency.

        SELECT * FROM zmis_ward_bed_occupency
        WHERE currentbed1 = @lv_bed_id
        INTO TABLE @lt_mis_ward.

*        APPEND ls_mis_ward TO lt_mis_ward.
*        CLEAR ls_mis_ward.

        DATA lv_mis_ward_c TYPE i.
        lv_mis_ward_c = lines( lt_mis_ward ).

        IF lv_mis_ward_c EQ sy-tabix.
          IF lv_bed_id IS NOT INITIAL.
            SELECT SINGLE * FROM zbed_master_dtld WHERE bedid = @lv_bed_id
                                                    AND upper( location ) = upper( @lv_location )
                                                    INTO @DATA(ls_present_bed).

            IF sy-subrc = 0.
              ls_bed-bedid        = ls_present_bed-bedid.
              ls_bed-bed_type     = ls_present_bed-bed_type.
              ls_bed-location     = lv_location.
              ls_bed-availability = lv_avl.
              ls_bed-floor        = ls_present_bed-floor.
              ls_bed-ward_no      = ls_present_bed-ward_no.
              ls_bed-ward_desc    = ls_present_bed-ward_desc.
              ls_bed-zcreatedby   = ls_present_bed-zcreatedby.
              ls_bed-zcreatedat   = ls_present_bed-zcreatedat.

              MODIFY zbed_master_dtld FROM @ls_bed.
              CLEAR : ls_bed, ls_present_bed, chang_bed_id, max_slno, discharge_date, lv_location.
            ENDIF.
          ENDIF.
        ENDIF.

        "------------------------------------------Bed Status After Reopen Bill---------------------
        DATA: lt_adm_disw TYPE STANDARD TABLE OF zipd_adm,
              ls_adm_disw TYPE zipd_adm.

        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @ls_discharge-admissionid
        INTO @ls_adm_disw.

        ls_adm_disw-diswflag = 'DISWARD'.

        MODIFY zipd_adm FROM @ls_adm_disw.
        CLEAR ls_discharge.
      ENDLOOP.

    ENDIF.

    " ---Delete Discharge Ward ---
    IF delete-zhims_i_ipd_disward IS NOT INITIAL.
      LOOP AT delete-zhims_i_ipd_disward INTO DATA(ls_deleted_key).

        SELECT SINGLE zloc_detl FROM zpatient_reg WHERE customerid = @ls_deleted_key-patientid INTO @lv_location.
        SELECT SINGLE zeffectdt FROM zipd_discharge WHERE zpatientid = @ls_deleted_key-patientid
                                                      AND zadmissionid = @ls_deleted_key-admissionid
                                                      INTO @discharge_date.
        SELECT MAX( sl_no ) FROM zipd_bed_item WHERE adm_id = @ls_deleted_key-admissionid
                                                 AND patient_id = @ls_deleted_key-patientid
                                                 AND sl_no NE 3301 INTO @max_slno.
        CLEAR lv_bed_id.
        IF max_slno IS NOT INITIAL.
          SELECT SINGLE presentbedid FROM zipd_bed_item WHERE adm_id = @ls_deleted_key-admissionid
                                                          AND sl_no = @max_slno
                                                          AND todt = @discharge_date
                                                          INTO @chang_bed_id.
          lv_bed_id = chang_bed_id.
        ELSE.
          SELECT SINGLE alloc_bed FROM zipd_adm WHERE adm_id = @ls_deleted_key-admissionid INTO @lv_bed_id.
        ENDIF.

        SELECT SINGLE * FROM zmis_ward_bed_occupency
        WHERE currentbed1 = @lv_bed_id
        INTO @DATA(lv_mis_ward).

        IF lv_mis_ward IS INITIAL.
          IF lv_bed_id IS NOT INITIAL.
            SELECT SINGLE * FROM zbed_master_dtld WHERE bedid = @lv_bed_id
                                                    AND upper( location ) = upper( @lv_location )
                                                    INTO @ls_present_bed.

            IF sy-subrc = 0.
              ls_bed-bedid        = ls_present_bed-bedid.
              ls_bed-bed_type     = ls_present_bed-bed_type.
              ls_bed-location     = lv_location.
              ls_bed-availability = lv_occu.
              ls_bed-floor        = ls_present_bed-floor.
              ls_bed-ward_no      = ls_present_bed-ward_no.
              ls_bed-ward_desc    = ls_present_bed-ward_desc.
              ls_bed-zcreatedby   = ls_present_bed-zcreatedby.
              ls_bed-zcreatedat   = ls_present_bed-zcreatedat.

              MODIFY zbed_master_dtld FROM @ls_bed.
              CLEAR : ls_bed, ls_present_bed, chang_bed_id, max_slno, discharge_date, lv_location, ls_deleted_key.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.
    "------------------------------End Bed Status Update-------------Date : 12-01-2026-------------------------------------

    DATA: zipd_disward               TYPE STANDARD TABLE OF zipd_disward,
          zipd_disward_log_create    TYPE STANDARD TABLE OF zipd_disward_log,
          zipd_disward_log_update    TYPE STANDARD TABLE OF zipd_disward_log,
          zipd_disward_log_delete    TYPE STANDARD TABLE OF zipd_disward_log,
          ls_zipd_disward_log_update TYPE zipd_disward_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZOPD_DISW'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    IF  create-zhims_i_ipd_disward IS NOT INITIAL.

      zipd_disward = CORRESPONDING #( create-zhims_i_ipd_disward ).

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

      LOOP AT zipd_disward ASSIGNING FIELD-SYMBOL(<zhims_i_ipd_disw_log_create>).
****************for ipd patient bill dischaege ward check for MIS**********changed by anannya 07.08.2025********

        SELECT SINGLE * FROM zipd_fbill_hdr WHERE patient_id = @<zhims_i_ipd_disw_log_create>-patientid
        AND adm_id = @<zhims_i_ipd_disw_log_create>-admissionid INTO @DATA(ls_patient_bill).
        IF ls_patient_bill-disward_flag IS INITIAL.
          ls_patient_bill-disward_flag = abap_true.
          MODIFY zipd_fbill_hdr FROM @ls_patient_bill.
          CLEAR ls_patient_bill.
        ENDIF.
************************************************************************************************
        GET TIME STAMP FIELD ztime.

        ls_zipd_disward_log_update-logid = lv_number.
        ls_zipd_disward_log_update-patientid = <zhims_i_ipd_disw_log_create>-patientid.
        ls_zipd_disward_log_update-admissionid = <zhims_i_ipd_disw_log_create>-admissionid.
        ls_zipd_disward_log_update-diswardid = <zhims_i_ipd_disw_log_create>-diswardid.
        ls_zipd_disward_log_update-dischargeid = <zhims_i_ipd_disw_log_create>-dischargeid.
        ls_zipd_disward_log_update-patientname = <zhims_i_ipd_disw_log_create>-patientname.
        ls_zipd_disward_log_update-zdate = <zhims_i_ipd_disw_log_create>-zdate.
        ls_zipd_disward_log_update-ztime = <zhims_i_ipd_disw_log_create>-ztime.
        ls_zipd_disward_log_update-zcreatedby = <zhims_i_ipd_disw_log_create>-zcreatedby.
        ls_zipd_disward_log_update-zcreatedat = <zhims_i_ipd_disw_log_create>-zcreatedat.
        ls_zipd_disward_log_update-zchngdby   = <zhims_i_ipd_disw_log_create>-zchngdby.
        ls_zipd_disward_log_update-zchangedby  = sy-uname.
        ls_zipd_disward_log_update-zchangeat   = ztime.
        ls_zipd_disward_log_update-changing_operation = 'CREATE'.
        ls_zipd_disward_log_update-zlcllastchanged   = <zhims_i_ipd_disw_log_create>-zlcllastchanged.
        ls_zipd_disward_log_update-zlastchanged   = <zhims_i_ipd_disw_log_create>-zlastchanged.
        APPEND ls_zipd_disward_log_update TO zipd_disward_log_create.
      ENDLOOP.
      IF zipd_disward_log_create IS NOT INITIAL.
        INSERT zipd_disward_log FROM TABLE @zipd_disward_log_create.
      ENDIF.
    ENDIF.

    IF  update-zhims_i_ipd_disward IS NOT INITIAL.

      zipd_disward = CORRESPONDING #( update-zhims_i_ipd_disward ).

      TRY.

          lo_get_number = cl_numberrange_buffer=>get_instance(  ).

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

        CATCH cx_number_ranges INTO lr_error.

      ENDTRY.

      LOOP AT zipd_disward ASSIGNING FIELD-SYMBOL(<zhims_i_ipd_disw_log_update>).
        GET TIME STAMP FIELD ztime.

        ls_zipd_disward_log_update-logid = lv_number.
        ls_zipd_disward_log_update-patientid = <zhims_i_ipd_disw_log_update>-patientid.
        ls_zipd_disward_log_update-admissionid = <zhims_i_ipd_disw_log_update>-admissionid.
        ls_zipd_disward_log_update-diswardid = <zhims_i_ipd_disw_log_update>-diswardid.
        ls_zipd_disward_log_update-dischargeid = <zhims_i_ipd_disw_log_update>-dischargeid.
        ls_zipd_disward_log_update-patientname = <zhims_i_ipd_disw_log_update>-patientname.
        ls_zipd_disward_log_update-zdate = <zhims_i_ipd_disw_log_update>-zdate.
        ls_zipd_disward_log_update-ztime = <zhims_i_ipd_disw_log_update>-ztime.
        ls_zipd_disward_log_update-zcreatedby = <zhims_i_ipd_disw_log_update>-zcreatedby.
        ls_zipd_disward_log_update-zcreatedat = <zhims_i_ipd_disw_log_update>-zcreatedat.
        ls_zipd_disward_log_update-zchngdby   = <zhims_i_ipd_disw_log_update>-zchngdby.
        ls_zipd_disward_log_update-zchangedby  = sy-uname.
        ls_zipd_disward_log_update-zchangeat   = ztime.
        ls_zipd_disward_log_update-changing_operation = 'UPDATE'.
        ls_zipd_disward_log_update-zlcllastchanged   = <zhims_i_ipd_disw_log_update>-zlcllastchanged.
        ls_zipd_disward_log_update-zlastchanged   = <zhims_i_ipd_disw_log_update>-zlastchanged.
        APPEND ls_zipd_disward_log_update TO zipd_disward_log_update.
      ENDLOOP.
      IF zipd_disward_log_update IS NOT INITIAL.
        INSERT zipd_disward_log FROM TABLE @zipd_disward_log_update.
      ENDIF.
    ENDIF.

    IF  delete-zhims_i_ipd_disward IS NOT INITIAL.

      zipd_disward = CORRESPONDING #( delete-zhims_i_ipd_disward ).

      TRY.

          lo_get_number = cl_numberrange_buffer=>get_instance(  ).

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

        CATCH cx_number_ranges INTO lr_error.

      ENDTRY.

      LOOP AT zipd_disward ASSIGNING FIELD-SYMBOL(<zhims_i_ipd_disw_log_delete>).
        GET TIME STAMP FIELD ztime.

        ls_zipd_disward_log_update-logid = lv_number.
        ls_zipd_disward_log_update-patientid = <zhims_i_ipd_disw_log_delete>-patientid.
        ls_zipd_disward_log_update-admissionid = <zhims_i_ipd_disw_log_delete>-admissionid.
        ls_zipd_disward_log_update-diswardid = <zhims_i_ipd_disw_log_delete>-diswardid.
        ls_zipd_disward_log_update-dischargeid = <zhims_i_ipd_disw_log_delete>-dischargeid.
        ls_zipd_disward_log_update-patientname = <zhims_i_ipd_disw_log_delete>-patientname.
        ls_zipd_disward_log_update-zdate = <zhims_i_ipd_disw_log_delete>-zdate.
*        ls_zipd_disward_log_update-ztime = <zhims_i_ipd_disw_log_delete>-ztime.
        ls_zipd_disward_log_update-zcreatedby = <zhims_i_ipd_disw_log_delete>-zcreatedby.
        ls_zipd_disward_log_update-zcreatedat = <zhims_i_ipd_disw_log_delete>-zcreatedat.
        ls_zipd_disward_log_update-zchngdby   = <zhims_i_ipd_disw_log_delete>-zchngdby.
        ls_zipd_disward_log_update-zchangedby  = sy-uname.
        ls_zipd_disward_log_update-zchangeat   = ztime.
        ls_zipd_disward_log_update-changing_operation = 'DELETE'.
*        ls_zipd_disward_log_update-zlcllastchanged   = <zhims_i_ipd_disw_log_create>-zlcllastchanged.
*        ls_zipd_disward_log_update-zlastchanged   = <zhims_i_ipd_disw_log_create>-zlastchanged.
        APPEND ls_zipd_disward_log_update TO zipd_disward_log_delete.
      ENDLOOP.
      IF zipd_disward_log_delete IS NOT INITIAL.
        INSERT zipd_disward_log FROM TABLE @zipd_disward_log_delete.
      ENDIF.
    ENDIF.

    "--------------------------------------Delete Part1 Bill After Delete Discharge Ward---------------------------------------------------------------"
    IF delete-zhims_i_ipd_disward IS NOT INITIAL.
      LOOP AT delete-zhims_i_ipd_disward INTO DATA(ls_deleted).

        SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @ls_deleted-Admissionid INTO @DATA(ls_part1).
        IF ls_part1-finalattachment IS NOT INITIAL.
          ls_part1-finalattachment = ''.
          ls_part1-finalfilename = ''.
          ls_part1-finalmimetype = ''.
        ENDIF.
        MODIFY zipd_fbill_hdr FROM @ls_part1.

      ENDLOOP.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_disward DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 900000000,
               c_max TYPE i VALUE 999999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_disward RESULT result.
    METHODS setdatetime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_disward~setdatetime.
    METHODS updatebedstatus FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_disward~updatebedstatus.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_disward~mandatory_field.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_disward RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_disward RESULT result.
    METHODS actual_dischargeward FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_disward~actual_dischargeward.
    METHODS checkdischward FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_disward~checkdischward.
    METHODS checkpart1bill FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_disward~checkpart1bill.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_disward.

ENDCLASS.

CLASS lhc_zhims_i_ipd_disward IMPLEMENTATION.

  METHOD get_instance_authorizations.



  ENDMETHOD.

  METHOD earlynumbering_create.

    SELECT SINGLE FROM zipd_disward FIELDS MAX( diswardid ) INTO @DATA(id_max).
    SELECT SINGLE FROM zipd_disward_dt FIELDS MAX( diswardid ) INTO @DATA(id_max1).
*    LOOP AT entities INTO DATA(entity).
*      IF id_max IS INITIAL AND id_max1 IS INITIAL.
*        id_max = c_min.
*      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
*        id_max =  id_max1 + 1.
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
*      entity-diswardid = id_max.
**      APPEND CORRESPONDING #( entity )
*      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
*      TO mapped-zhims_i_ipd_disward.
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
          entity-diswardid = id_max .

          APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
      TO mapped-zhims_i_ipd_disward.
        ELSE.
          DATA: lv_object TYPE c LENGTH 10  VALUE  'ZNR_DISWAR'.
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
              entity-diswardid = lv_number .
              APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
              TO mapped-zhims_i_ipd_disward.
            CATCH cx_number_ranges INTO DATA(lr_error).

          ENDTRY.
        ENDIF.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD setdatetime.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_disward,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_disward,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_disward.
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).


    READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
    ENTITY zhims_i_ipd_disward  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(ipd_discharge)
     FAILED DATA(discharge_failed).

    MODIFY ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
   ENTITY zhims_i_ipd_disward

   UPDATE
   FIELDS ( zdate ztime ) WITH
     VALUE #( FOR discharge IN ipd_discharge (

                   %key = discharge-%key
                   %is_draft = discharge-%is_draft

                   zdate = systime_date
                   ztime = systime_local
                %control = VALUE #(

                   zdate            = if_abap_behv=>mk-on
                   ztime            = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.
  ENDMETHOD.

  METHOD updatebedstatus.
  ENDMETHOD.

  METHOD mandatory_field.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_disward.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_disward.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
    ENTITY zhims_i_ipd_disward
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_disward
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_disward.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_disward.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDDISHW'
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

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDDISHW'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
   ENTITY zhims_i_ipd_disward  ALL FIELDS WITH
    CORRESPONDING #( keys )
   RESULT DATA(ipd_discharge)
    FAILED DATA(discharge_failed).

    LOOP AT ipd_discharge INTO DATA(ls_disward).
      SELECT SINGLE * FROM zipd_disward WHERE admissionid = @ls_disward-admissionid
      AND diswardid = @ls_disward-diswardid AND patientid = @ls_disward-patientid
      INTO @DATA(ls_disdb).
      APPEND VALUE #(
    %tky = ls_disward-%tky


   %action-edit  = COND #( WHEN (   ls_auth-updateflag = abap_true )
                                   OR ls_disdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN (    ls_auth-updateflag = abap_true )
                                   OR ls_disdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN (  ls_auth-deleteflag = abap_true )
                                   OR ls_disdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD actual_dischargeward.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_disward.
    DATA reported_patient2 LIKE LINE OF reported-zhims_i_ipd_disward.
    DATA failed_patient LIKE LINE OF failed-zhims_i_ipd_disward.
    DATA lv_exqty TYPE i.
    DATA it_service TYPE STANDARD TABLE OF zipd_disward .
    DATA error_name TYPE sxco_ad_object_name.

    READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
    ENTITY zhims_i_ipd_disward  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(ipd_discharge)
    FAILED DATA(discharge_failed).

    LOOP AT ipd_discharge INTO DATA(ls_disward).
      IF ls_disward-actdisward = abap_true.
        reported_patient-%msg = new_message_with_text(
         severity = if_abap_behv_message=>severity-warning
*         text     = |Are you sure about discharge from ward?| ).
         text     = |The Patient has been formally released| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

        APPEND reported_patient  TO reported-zhims_i_ipd_disward.

*        IF reported_patient IS NOT INITIAL.
*          reported_patient2-%msg = new_message_with_text(
*           severity = if_abap_behv_message=>severity-information
*           text     = |Discharge from ward completed| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient2  TO reported-zhims_i_ipd_disward.
*        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD checkdischward.

    DATA report_error LIKE LINE OF reported-zhims_i_ipd_disward.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_disward.
    DATA error_name TYPE sxco_ad_object_name.

    READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
    ENTITY zhims_i_ipd_disward  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_discharge).

    LOOP AT it_discharge INTO DATA(ls_discharge).

      SELECT SINGLE * FROM zipd_disward
      WHERE patientid = @ls_discharge-patientid
      AND admissionid = @ls_discharge-admissionid
      INTO @DATA(ls_predis).

      IF ls_predis-diswardid IS NOT INITIAL.
        failed_error-%key = ls_discharge-%key.
        report_error-%element-%field-admissionid = if_abap_behv=>mk-on.
        error_name =  'Admission No'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |ADMISSIONID| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |{ ls_discharge-admissionid } is already discharge ward | ).
        APPEND report_error  TO reported-zhims_i_ipd_disward.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_ipd_disward.
        CLEAR: failed_error.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD checkpart1bill.

    DATA report_error LIKE LINE OF reported-zhims_i_ipd_disward.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_disward.
    DATA error_name TYPE sxco_ad_object_name.

    READ ENTITIES OF zhims_i_ipd_disward IN LOCAL MODE
    ENTITY zhims_i_ipd_disward  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_disch_ward).

    LOOP AT it_disch_ward INTO DATA(ls_disch_ward).

      SELECT SINGLE * FROM zipd_fbill_hdr
      WHERE patient_id = @ls_disch_ward-Patientid
      AND adm_id = @ls_disch_ward-Admissionid
      INTO @DATA(ls_fbill).

      IF ls_fbill-finalattachment IS INITIAL.
        failed_error-%key = ls_disch_ward-%key.
        report_error-%element-%field-admissionid = if_abap_behv=>mk-on.
        error_name =  'Admission No'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |ADMISSIONID| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |Generate Final Bill in this { ls_disch_ward-admissionid }| ).
        APPEND report_error  TO reported-zhims_i_ipd_disward.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_ipd_disward.
        CLEAR: failed_error.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
