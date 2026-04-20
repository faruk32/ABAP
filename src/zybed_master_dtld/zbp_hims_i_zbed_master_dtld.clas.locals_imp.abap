CLASS lsc_zhims_i_zbed_master_dtld DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_zbed_master_dtld IMPLEMENTATION.

  METHOD save_modified.

    "--------------------------------------------------------
    " Log Generation for Bed Master Details | Started Here
    " Developer: Pritam Chattopadhyay
    "--------------------------------------------------------

    " Internal tables and work areas for Bed Master header data and log table
    DATA: lt_zbed_master   TYPE STANDARD TABLE OF zbed_master_dtld,
          lt_zbed_mstr_log TYPE STANDARD TABLE OF zbed_mstr_log,
          ls_zbed_mstr_log TYPE zbed_mstr_log.

    " Variables for number range
    DATA: LV_OBJECT            TYPE C LENGTH 10 VALUE 'ZNR_BEDLOG',  " Number range object name
          LV_INTERVAL          TYPE C LENGTH 2  VALUE '1',
          LV_QUANTITY          TYPE N LENGTH 20 VALUE '1',
          LV_YEAR              TYPE N LENGTH 4 VALUE 2025,
          LV_NUMBER            TYPE N LENGTH 20,
          LV_RETURNED_QUANTITY TYPE N LENGTH 20.

    " Timestamp variable
    DATA: ztime TYPE tzntstmps.

    " Number range class instance
    DATA: lo_get_number TYPE REF TO cl_numberrange_buffer.

    "--------------------------------------------------------
    " Create Instance for Number Range Buffer class
    "--------------------------------------------------------
    lo_get_number = cl_numberrange_buffer=>get_instance( ).

    "--------------------------------------------------------
    " --------------- CREATE OPERATION ----------------------
    "--------------------------------------------------------
    IF create-zhims_i_zbed_master_dtld IS NOT INITIAL.

      " Map data from buffer to internal table
      lt_zbed_master = CORRESPONDING #( create-zhims_i_zbed_master_dtld
                                        MAPPING
                                        bedid        = bedid
                                        bed_type     = bedtype
                                        location     = location
                                        floor        = floor
                                        ward_no      = wardno
                                        ward_desc    = warddesc
                                        availability = availability
                                        dummystatus  = dummystatus
                                        zcreatedby   = zcreatedby
                                        zcreatedat   = zcreatedat
                                        zchngdby     = zchngdby
                                        zlastchanged = zlastchanged
                                        zlcllastchanged = zlcllastchanged
                                      ).

      " Get next number from number range
      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_create).
      ENDTRY.

      " Loop through new created records and prepare log
      LOOP AT lt_zbed_master INTO DATA(ls_bed_master_create).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_zbed_mstr_log.
        MOVE-CORRESPONDING ls_bed_master_create TO ls_zbed_mstr_log.
        ls_zbed_mstr_log-logid              = lv_number.
        ls_zbed_mstr_log-zchangedby         = sy-uname.
        ls_zbed_mstr_log-zchangeat          = ztime.
        ls_zbed_mstr_log-changing_operation = 'CREATE'.
        APPEND ls_zbed_mstr_log TO lt_zbed_mstr_log.
      ENDLOOP.

      " Insert log records into log table
      IF lt_zbed_mstr_log IS NOT INITIAL.
        INSERT zbed_mstr_log FROM TABLE @lt_zbed_mstr_log.
      ENDIF.

    ENDIF.

    "--------------------------------------------------------
    " --------------- UPDATE OPERATION ----------------------
    "--------------------------------------------------------
    IF update-zhims_i_zbed_master_dtld IS NOT INITIAL.

      lt_zbed_master = CORRESPONDING #( update-zhims_i_zbed_master_dtld
                                        MAPPING
                                        bedid        = bedid
                                        bed_type     = bedtype
                                        location     = location
                                        floor        = floor
                                        ward_no      = wardno
                                        ward_desc    = warddesc
                                        availability = availability
                                        dummystatus  = dummystatus
                                        zcreatedby   = zcreatedby
                                        zcreatedat   = zcreatedat
                                        zchngdby     = zchngdby
                                        zlastchanged = zlastchanged
                                        zlcllastchanged = zlcllastchanged
                                      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_update).
      ENDTRY.

      LOOP AT lt_zbed_master INTO DATA(ls_bed_master_update).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_zbed_mstr_log.
        MOVE-CORRESPONDING ls_bed_master_update TO ls_zbed_mstr_log.
        ls_zbed_mstr_log-logid              = lv_number.
        ls_zbed_mstr_log-zchangedby         = sy-uname.
        ls_zbed_mstr_log-zchangeat          = ztime.
        ls_zbed_mstr_log-changing_operation = 'UPDATE'.
        APPEND ls_zbed_mstr_log TO lt_zbed_mstr_log.
      ENDLOOP.

      IF lt_zbed_mstr_log IS NOT INITIAL.
        INSERT zbed_mstr_log FROM TABLE @lt_zbed_mstr_log.
      ENDIF.

    ENDIF.

    "--------------------------------------------------------
    " --------------- DELETE OPERATION ----------------------
    "--------------------------------------------------------
    IF delete-zhims_i_zbed_master_dtld IS NOT INITIAL.

      lt_zbed_master = CORRESPONDING #( delete-zhims_i_zbed_master_dtld
                                        MAPPING
                                        bedid        = bedid
                                        bed_type     = bedtype
                                        location     = location
*                                        floor        = floor
*                                        ward_no      = wardno
*                                        ward_desc    = warddesc
*                                        availability = availability
*                                        dummystatus  = dummystatus
*                                        zcreatedby   = zcreatedby
*                                        zcreatedat   = zcreatedat
*                                        zchngdby     = zchngdby
*                                        zlastchanged = zlastchanged
*                                        zlcllastchanged = zlcllastchanged
                                      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_delete).
      ENDTRY.

      LOOP AT lt_zbed_master INTO DATA(ls_bed_master_delete).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_zbed_mstr_log.
        MOVE-CORRESPONDING ls_bed_master_delete TO ls_zbed_mstr_log.
        ls_zbed_mstr_log-logid              = lv_number.
        ls_zbed_mstr_log-zchangedby         = sy-uname.
        ls_zbed_mstr_log-zchangeat          = ztime.
        ls_zbed_mstr_log-changing_operation = 'DELETE'.
        APPEND ls_zbed_mstr_log TO lt_zbed_mstr_log.
      ENDLOOP.

      IF lt_zbed_mstr_log IS NOT INITIAL.
        INSERT zbed_mstr_log FROM TABLE @lt_zbed_mstr_log.
      ENDIF.

    ENDIF.

    "--------------------------------------------------------
    " Log Generation for Bed Master Details | Ended Here
    " Developer: Pritam Chattopadhyay
    "--------------------------------------------------------

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zbed_master_dtld DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbed_master_dtld RESULT result.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zbed_master_dtld~mandatory_field.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zbed_master_dtld RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zbed_master_dtld RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_zbed_master_dtld IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD mandatory_field.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zbed_master_dtld.
    DATA reported_patient LIKE LINE OF reported-zhims_i_zbed_master_dtld.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_zbed_master_dtld IN LOCAL MODE
    ENTITY zhims_i_zbed_master_dtld
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zbed_master_dtld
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zbed_master_dtld.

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

          APPEND reported_patient  TO reported-zhims_i_zbed_master_dtld.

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
    WHERE appname = 'BEDMAS'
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

  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'BEDMAS'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_zbed_master_dtld IN LOCAL MODE
    ENTITY zhims_i_zbed_master_dtld
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(bed_master).

    LOOP AT bed_master INTO DATA(ls_bed).
      SELECT SINGLE * FROM zbed_master_dtld WHERE
              bedid     = @ls_bed-bedid
          AND bed_type  = @ls_bed-bedtype
          AND location  = @ls_bed-location
           INTO @DATA(beddb).

      APPEND VALUE #(

     %tky = ls_bed-%tky

   %field-Floor    = COND #( WHEN ls_bed-Availability IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-read_only
                                       ELSE if_abap_behv=>fc-f-unrestricted )

   %field-WardNo    = COND #( WHEN ls_bed-Availability IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-read_only
                                       ELSE if_abap_behv=>fc-f-unrestricted )

   %field-WardDesc    = COND #( WHEN ls_bed-Availability IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-read_only
                                       ELSE if_abap_behv=>fc-f-unrestricted )

   %field-Dummystatus   = COND #( WHEN ls_bed-Availability IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-read_only
                                       ELSE if_abap_behv=>fc-f-unrestricted )

   %action-edit  = COND #( WHEN  ls_auth-updateflag = abap_true
                                   OR beddb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR beddb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR beddb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled ) ) TO result.
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
