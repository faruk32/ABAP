CLASS lsc_zhims_i_patient_reg DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

*  PRIVATE SECTION.

************************** Start: For Log Mechanism | Pritam Chattopadhyay | 31-07-25 ********************************
    " Constants for number range
    CONSTANTS: c_object   TYPE c LENGTH 10 VALUE 'ZNR_PATREG',
               c_interval TYPE c LENGTH 2  VALUE '01'.

    " Types for field comparison
    TYPES: BEGIN OF ty_field_change,
             field_name TYPE string,
             old_value  TYPE string,
             new_value  TYPE string,
           END OF ty_field_change,
           tt_field_changes TYPE STANDARD TABLE OF ty_field_change WITH NON-UNIQUE DEFAULT KEY.

    TYPES: tt_zpat_field_log TYPE TABLE OF zpat_field_log WITH NON-UNIQUE DEFAULT KEY.

    " Method to get next log ID
    METHODS: get_next_log_id
      RETURNING VALUE(rv_log_id) TYPE string
      RAISING   cx_number_ranges.

    " Method to generate session ID for grouping related changes
    METHODS: get_session_id
      RETURNING VALUE(rv_session_id) TYPE string.

    " Method to compare records and find changed fields
    METHODS: compare_records
      IMPORTING ir_old_record     TYPE REF TO data
                ir_new_record     TYPE REF TO data
      RETURNING VALUE(rt_changes) TYPE tt_field_changes.

    " Method to create complete log entry
    METHODS: create_complete_log_entry
      IMPORTING iv_patient_id   TYPE string
                iv_operation    TYPE string
                iv_session_id   TYPE string
                ir_data         TYPE REF TO data
                iv_change_count TYPE i DEFAULT 0
      RETURNING VALUE(rs_log)   TYPE zpatient_reg_log.

    " Method to create field-level log entries
    METHODS: create_field_log_entries
      IMPORTING iv_patient_id        TYPE string
                iv_operation         TYPE string
                iv_session_id        TYPE string
                iv_log_id            TYPE string
                it_field_changes     TYPE tt_field_changes
      RETURNING VALUE(rt_field_logs) TYPE tt_zpat_field_log.

************************** End: For Log Mechanism | Pritam Chattopadhyay | 31-07-25 ********************************
ENDCLASS.

CLASS lsc_zhims_i_patient_reg IMPLEMENTATION.

  METHOD save_modified.

************************** Start: For Log Mechanism | Pritam Chattopadhyay | 01-08-25 ********************************
    DATA: lt_patient_data  TYPE STANDARD TABLE OF zpatient_reg,
          lt_complete_log  TYPE STANDARD TABLE OF zpatient_reg_log,
          lt_field_log     TYPE STANDARD TABLE OF zpat_field_log,
          ls_complete_log  TYPE zpatient_reg_log,
          lv_timestamp     TYPE tzntstmps,
          lv_log_id        TYPE string,
          lv_session_id    TYPE string,
          lt_field_changes TYPE tt_field_changes,
          lt_current_data  TYPE STANDARD TABLE OF zpatient_reg,
          lt_original_data TYPE STANDARD TABLE OF zpatient_reg.

    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_PATREG',
          lv_interval          TYPE c LENGTH 2  VALUE '01',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    " Get current timestamp and session ID once for all operations
    GET TIME STAMP FIELD lv_timestamp.
    lv_session_id = me->get_session_id( ).

    "===========================================================================
    " HANDLE CREATE OPERATIONS - Complete record logging
    "===========================================================================
    IF create-zhims_i_patient_reg IS NOT INITIAL.

      lt_patient_data = CORRESPONDING #( create-zhims_i_patient_reg ).

      LOOP AT lt_patient_data ASSIGNING FIELD-SYMBOL(<ls_create>).

        TRY.
            " Get unique log ID for this operation
            lv_log_id = me->get_next_log_id( ).

            " Create complete log entry for CREATE
            ls_complete_log = me->create_complete_log_entry(
              iv_patient_id   = |{ <ls_create>-zpatient_id }|
              iv_operation    = 'CREATE'
              iv_session_id   = lv_session_id
              ir_data         = REF #( <ls_create> )
              iv_change_count = 0
            ).

            ls_complete_log-logid = lv_log_id.
            ls_complete_log-zchangeat = lv_timestamp.
            ls_complete_log-zchangedby = sy-uname.

            APPEND ls_complete_log TO lt_complete_log.

            " For CREATE, log all non-initial fields as "new" values
            CLEAR: lt_field_changes.
            " Add field change entries for all populated fields

            IF <ls_create>-zpatient_id IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPATIENT_ID' old_value = '' new_value = |{ <ls_create>-zpatient_id }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-externalcustomer IS NOT INITIAL.
              APPEND VALUE #( field_name = 'EXTERNALCUSTOMER' old_value = '' new_value = |{ <ls_create>-externalcustomer }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-customerid IS NOT INITIAL.
              APPEND VALUE #( field_name = 'CUSTOMERID' old_value = '' new_value = |{ <ls_create>-customerid }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zloc_detl IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLOC_DETL' old_value = '' new_value = |{ <ls_create>-zloc_detl }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zvalid_from IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZVALID_FROM' old_value = '' new_value = |{ <ls_create>-zvalid_from }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zvalid_to IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZVALID_TO' old_value = '' new_value = |{ <ls_create>-zvalid_to }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-ztitle IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZTITLE' old_value = '' new_value = |{ <ls_create>-ztitle }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zfname IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZFNAME' old_value = '' new_value = |{ <ls_create>-zfname }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zmname IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMNAME' old_value = '' new_value = |{ <ls_create>-zmname }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zlname IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLNAME' old_value = '' new_value = |{ <ls_create>-zlname }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-concatenated_name IS NOT INITIAL.
              APPEND VALUE #( field_name = 'CONCATENATED_NAME' old_value = '' new_value = |{ <ls_create>-concatenated_name }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-concatenated_add IS NOT INITIAL.
              APPEND VALUE #( field_name = 'CONCATENATED_ADD' old_value = '' new_value = |{ <ls_create>-concatenated_add }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zmarital_status IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMARITAL_STATUS' old_value = '' new_value = |{ <ls_create>-zmarital_status }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zreligion IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZRELIGION' old_value = '' new_value = |{ <ls_create>-zreligion }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zdob IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZDOB' old_value = '' new_value = |{ <ls_create>-zdob }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zaccu_dob IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZACCU_DOB' old_value = '' new_value = |{ <ls_create>-zaccu_dob }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zage IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZAGE' old_value = '' new_value = |{ <ls_create>-zage }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zage_unit IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZAGE_UNIT' old_value = '' new_value = |{ <ls_create>-zage_unit }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zethnicity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZETHNICITY' old_value = '' new_value = |{ <ls_create>-zethnicity }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zblood_grp IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZBLOOD_GRP' old_value = '' new_value = |{ <ls_create>-zblood_grp }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zgender IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZGENDER' old_value = '' new_value = |{ <ls_create>-zgender }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zpattype IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPATTYPE' old_value = '' new_value = |{ <ls_create>-zpattype }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcountry IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCOUNTRY' old_value = '' new_value = |{ <ls_create>-zcountry }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zaadhar_no IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZAADHAR_NO' old_value = '' new_value = |{ <ls_create>-zaadhar_no }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zpassport IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPASSPORT' old_value = '' new_value = |{ <ls_create>-zpassport }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcard_assgn IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCARD_ASSGN' old_value = '' new_value = |{ <ls_create>-zcard_assgn }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zreg_typ IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZREG_TYP' old_value = '' new_value = |{ <ls_create>-zreg_typ }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zstr_adr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZSTR_ADR' old_value = '' new_value = |{ <ls_create>-zstr_adr }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zlocality IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLOCALITY' old_value = '' new_value = |{ <ls_create>-zlocality }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCITY' old_value = '' new_value = |{ <ls_create>-zcity }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zpin_code IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPIN_CODE' old_value = '' new_value = |{ <ls_create>-zpin_code }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-district IS NOT INITIAL.
              APPEND VALUE #( field_name = 'DISTRICT' old_value = '' new_value = |{ <ls_create>-district }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-provience IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PROVIENCE' old_value = '' new_value = |{ <ls_create>-provience }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zps IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPS' old_value = '' new_value = |{ <ls_create>-zps }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zpoofice IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPOOFICE' old_value = '' new_value = |{ <ls_create>-zpoofice }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zmob IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMOB' old_value = '' new_value = |{ <ls_create>-zmob }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zmob2 IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMOB2' old_value = '' new_value = |{ <ls_create>-zmob2 }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zemail IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZEMAIL' old_value = '' new_value = |{ <ls_create>-zemail }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-ziscontaddr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZISCONTADDR' old_value = '' new_value = |{ <ls_create>-ziscontaddr }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcstr_adr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCSTR_ADR' old_value = '' new_value = |{ <ls_create>-zcstr_adr }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zclocality IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCLOCALITY' old_value = '' new_value = |{ <ls_create>-zclocality }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zccity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCCITY' old_value = '' new_value = |{ <ls_create>-zccity }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcpin_code IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPIN_CODE' old_value = '' new_value = |{ <ls_create>-zcpin_code }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcps IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPS' old_value = '' new_value = |{ <ls_create>-zcps }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcpoofice IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPOOFICE' old_value = '' new_value = |{ <ls_create>-zcpoofice }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcphone_no IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPHONE_NO' old_value = '' new_value = |{ <ls_create>-zcphone_no }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zcemail IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCEMAIL' old_value = '' new_value = |{ <ls_create>-zcemail }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zisofcaddr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZISOFCADDR' old_value = '' new_value = |{ <ls_create>-zisofcaddr }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zostr_adr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOSTR_ADR' old_value = '' new_value = |{ <ls_create>-zostr_adr }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zolocality IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOLOCALITY' old_value = '' new_value = |{ <ls_create>-zolocality }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zocity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOCITY' old_value = '' new_value = |{ <ls_create>-zocity }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zopin_code IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPIN_CODE' old_value = '' new_value = |{ <ls_create>-zopin_code }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zops IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPS' old_value = '' new_value = |{ <ls_create>-zops }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zopoofice IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPOOFICE' old_value = '' new_value = |{ <ls_create>-zopoofice }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zophone_no IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPHONE_NO' old_value = '' new_value = |{ <ls_create>-zophone_no }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zoemail IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOEMAIL' old_value = '' new_value = |{ <ls_create>-zoemail }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zernam IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZERNAM' old_value = '' new_value = |{ <ls_create>-zernam }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zerdat IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZERDAT' old_value = '' new_value = |{ <ls_create>-zerdat }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-ztime IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZTIME' old_value = '' new_value = |{ <ls_create>-ztime }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-zpoststatus IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPOSTSTATUS' old_value = '' new_value = |{ <ls_create>-zpoststatus }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-boolean IS NOT INITIAL.
              APPEND VALUE #( field_name = 'BOOLEAN' old_value = '' new_value = |{ <ls_create>-boolean }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-attachment IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ATTACHMENT' old_value = '' new_value = |{ <ls_create>-attachment }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-mimetype IS NOT INITIAL.
              APPEND VALUE #( field_name = 'MIMETYPE' old_value = '' new_value = |{ <ls_create>-mimetype }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-filename IS NOT INITIAL.
              APPEND VALUE #( field_name = 'FILENAME' old_value = '' new_value = |{ <ls_create>-filename }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-ppattachment IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PPATTACHMENT' old_value = '' new_value = |{ <ls_create>-ppattachment }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-ppmimetype IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PPMIMETYPE' old_value = '' new_value = |{ <ls_create>-ppmimetype }| ) TO lt_field_changes.
            ENDIF.
            IF <ls_create>-ppfilename IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PPFILENAME' old_value = '' new_value = |{ <ls_create>-ppfilename }| ) TO lt_field_changes.
            ENDIF.
*            IF <LS_CREATE>-ZCREATEDBY IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZCREATEDBY' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZCREATEDBY }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZCREATEDAT IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZCREATEDAT' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZCREATEDAT }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZCHNGDBY IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZCHNGDBY' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZCHNGDBY }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZLCLLASTCHANGED IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZLCLLASTCHANGED' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZLCLLASTCHANGED }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZLASTCHANGED IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZLASTCHANGED' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZLASTCHANGED }| ) TO LT_FIELD_CHANGES.
*            ENDIF.


*            IF <LS_CREATE>-ZFNAME IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZFNAME' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZFNAME }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZLNAME IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZLNAME' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZLNAME }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZMOB IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZMOB' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZMOB }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZEMAIL IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZEMAIL' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZEMAIL }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZSTR_ADR IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZSTR_ADR' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZSTR_ADR }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZCITY IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZCITY' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZCITY }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZPIN_CODE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZPIN_CODE' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZPIN_CODE }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZAGE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZAGE' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZAGE }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZGENDER IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZGENDER' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZGENDER }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_CREATE>-ZPATTYPE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZPATTYPE' OLD_VALUE = '' NEW_VALUE = |{ <LS_CREATE>-ZPATTYPE }| ) TO LT_FIELD_CHANGES.
*            ENDIF.
            " Add more fields as needed...

            " Create field-level log entries
            DATA(lt_current_field_logs) = me->create_field_log_entries(
              iv_patient_id     = |{ <ls_create>-zpatient_id }|
              iv_operation      = 'CREATE'
              iv_session_id     = lv_session_id
              iv_log_id         = lv_log_id
              it_field_changes  = lt_field_changes
            ).
            APPEND LINES OF lt_current_field_logs TO lt_field_log.
*            APPEND LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH cx_number_ranges INTO DATA(lx_error).
*            MESSAGE e001(zpatient) WITH 'Error getting log ID:' lx_error->get_text( ).

        ENDTRY.

      ENDLOOP.

    ENDIF.

    "===========================================================================
    " HANDLE UPDATE OPERATIONS - Field-level change tracking
    "===========================================================================
    IF update-zhims_i_patient_reg IS NOT INITIAL.

      " First, read the current data from database (before changes)
      SELECT * FROM zpatient_reg
        FOR ALL ENTRIES IN @update-zhims_i_patient_reg
        WHERE zpatient_id = @update-zhims_i_patient_reg-zpatient_id
        INTO TABLE @lt_original_data.

      " Convert updated records
      lt_current_data = CORRESPONDING #( update-zhims_i_patient_reg ).

      LOOP AT lt_current_data ASSIGNING FIELD-SYMBOL(<ls_update>).

        " Find corresponding original record
        READ TABLE lt_original_data ASSIGNING FIELD-SYMBOL(<ls_original>)
          WITH KEY zpatient_id = <ls_update>-zpatient_id.

        IF <ls_original> IS ASSIGNED.

          TRY.
              " Get unique log ID for this operation
              lv_log_id = me->get_next_log_id( ).

              " Compare records to find changed fields

              lt_field_changes = me->compare_records(
                ir_old_record = REF #( <ls_original> )
                ir_new_record = REF #( <ls_update> )

              ).

              " Only log if there are actual changes
              IF lines( lt_field_changes ) > 0.

                " Create complete log entry for UPDATE
                ls_complete_log = me->create_complete_log_entry(
                  iv_patient_id   = |{ <ls_update>-zpatient_id }|
                  iv_operation    = 'UPDATE'
                  iv_session_id   = lv_session_id
                  ir_data         = REF #( <ls_update> )
                  iv_change_count = lines( lt_field_changes )
                ).

                ls_complete_log-logid = lv_log_id.
                ls_complete_log-zchangeat = lv_timestamp.
                ls_complete_log-zchangedby = sy-uname.

                APPEND ls_complete_log TO lt_complete_log.

                " Create field-level log entries
                lt_current_field_logs = me->create_field_log_entries(
                  iv_patient_id     = |{ <ls_update>-zpatient_id }|
                  iv_operation      = 'UPDATE'
                  iv_session_id     = lv_session_id
                  iv_log_id         = lv_log_id
                  it_field_changes  = lt_field_changes
                ).
                APPEND LINES OF lt_current_field_logs TO lt_field_log.
*                APPEND LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

              ENDIF.

            CATCH cx_number_ranges INTO lx_error.
*              MESSAGE e001(zpatient) WITH 'Error getting log ID:' lx_error->get_text( ).

          ENDTRY.

        ENDIF.

        UNASSIGN <ls_original>.

      ENDLOOP.

    ENDIF.

    "===========================================================================
    " HANDLE DELETE OPERATIONS - Complete record snapshot before deletion
    "===========================================================================
    IF delete-zhims_i_patient_reg IS NOT INITIAL.

      " Read current data before deletion
      READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
        ENTITY zhims_i_patient_reg
        ALL FIELDS WITH CORRESPONDING #( delete-zhims_i_patient_reg )
        RESULT DATA(lt_delete_data).

      LOOP AT lt_delete_data ASSIGNING FIELD-SYMBOL(<ls_delete>).

        TRY.
            " Get unique log ID for this operation
            lv_log_id = me->get_next_log_id( ).

            " Create complete log entry for DELETE (snapshot of deleted record)
            ls_complete_log = me->create_complete_log_entry(
              iv_patient_id   = |{ <ls_delete>-zpatient_id }|
              iv_operation    = 'DELETE'
              iv_session_id   = lv_session_id
              ir_data         = REF #( <ls_delete> )
              iv_change_count = 0
            ).

            ls_complete_log-logid = lv_log_id.
            ls_complete_log-zchangeat = lv_timestamp.
            ls_complete_log-zchangedby = sy-uname.

            APPEND ls_complete_log TO lt_complete_log.

            " For DELETE, log all populated fields as "deleted" values
            CLEAR: lt_field_changes.
            IF <ls_delete>-zpatient_id IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPATIENT_ID' old_value = |{ <ls_delete>-zpatient_id }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-externalcustomer IS NOT INITIAL.
              APPEND VALUE #( field_name = 'EXTERNALCUSTOMER' old_value = |{ <ls_delete>-externalcustomer }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-customerid IS NOT INITIAL.
              APPEND VALUE #( field_name = 'CUSTOMERID' old_value = |{ <ls_delete>-customerid }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zloc_detl IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLOC_DETL' old_value = |{ <ls_delete>-zloc_detl }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zvalid_from IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZVALID_FROM' old_value = |{ <ls_delete>-zvalid_from }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zvalid_to IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZVALID_TO' old_value = |{ <ls_delete>-zvalid_to }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-ztitle IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZTITLE' old_value = |{ <ls_delete>-ztitle }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zfname IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZFNAME' old_value = |{ <ls_delete>-zfname }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zmname IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMNAME' old_value = |{ <ls_delete>-zmname }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zlname IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLNAME' old_value = |{ <ls_delete>-zlname }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-concatenated_name IS NOT INITIAL.
              APPEND VALUE #( field_name = 'CONCATENATED_NAME' old_value = |{ <ls_delete>-concatenated_name }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-concatenated_add IS NOT INITIAL.
              APPEND VALUE #( field_name = 'CONCATENATED_ADD' old_value = |{ <ls_delete>-concatenated_add }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zmarital_status IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMARITAL_STATUS' old_value = |{ <ls_delete>-zmarital_status }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zreligion IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZRELIGION' old_value = |{ <ls_delete>-zreligion }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zdob IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZDOB' old_value = |{ <ls_delete>-zdob }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zaccu_dob IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZACCU_DOB' old_value = |{ <ls_delete>-zaccu_dob }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zage IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZAGE' old_value = |{ <ls_delete>-zage }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zage_unit IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZAGE_UNIT' old_value = |{ <ls_delete>-zage_unit }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zethnicity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZETHNICITY' old_value = |{ <ls_delete>-zethnicity }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zblood_grp IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZBLOOD_GRP' old_value = |{ <ls_delete>-zblood_grp }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zgender IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZGENDER' old_value = |{ <ls_delete>-zgender }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zpattype IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPATTYPE' old_value = |{ <ls_delete>-zpattype }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcountry IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCOUNTRY' old_value = |{ <ls_delete>-zcountry }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zaadhar_no IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZAADHAR_NO' old_value = |{ <ls_delete>-zaadhar_no }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zpassport IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPASSPORT' old_value = |{ <ls_delete>-zpassport }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcard_assgn IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCARD_ASSGN' old_value = |{ <ls_delete>-zcard_assgn }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zreg_typ IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZREG_TYP' old_value = |{ <ls_delete>-zreg_typ }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zstr_adr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZSTR_ADR' old_value = |{ <ls_delete>-zstr_adr }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zlocality IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLOCALITY' old_value = |{ <ls_delete>-zlocality }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCITY' old_value = |{ <ls_delete>-zcity }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zpin_code IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPIN_CODE' old_value = |{ <ls_delete>-zpin_code }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-district IS NOT INITIAL.
              APPEND VALUE #( field_name = 'DISTRICT' old_value = |{ <ls_delete>-district }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-provience IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PROVIENCE' old_value = |{ <ls_delete>-provience }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zps IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPS' old_value = |{ <ls_delete>-zps }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zpoofice IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPOOFICE' old_value = |{ <ls_delete>-zpoofice }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zmob IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMOB' old_value = |{ <ls_delete>-zmob }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zmob2 IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZMOB2' old_value = |{ <ls_delete>-zmob2 }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zemail IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZEMAIL' old_value = |{ <ls_delete>-zemail }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-ziscontaddr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZISCONTADDR' old_value = |{ <ls_delete>-ziscontaddr }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcstr_adr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCSTR_ADR' old_value = |{ <ls_delete>-zcstr_adr }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zclocality IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCLOCALITY' old_value = |{ <ls_delete>-zclocality }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zccity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCCITY' old_value = |{ <ls_delete>-zccity }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcpin_code IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPIN_CODE' old_value = |{ <ls_delete>-zcpin_code }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcps IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPS' old_value = |{ <ls_delete>-zcps }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcpoofice IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPOOFICE' old_value = |{ <ls_delete>-zcpoofice }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcphone_no IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCPHONE_NO' old_value = |{ <ls_delete>-zcphone_no }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcemail IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCEMAIL' old_value = |{ <ls_delete>-zcemail }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zisofcaddr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZISOFCADDR' old_value = |{ <ls_delete>-zisofcaddr }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zostr_adr IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOSTR_ADR' old_value = |{ <ls_delete>-zostr_adr }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zolocality IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOLOCALITY' old_value = |{ <ls_delete>-zolocality }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zocity IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOCITY' old_value = |{ <ls_delete>-zocity }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zopin_code IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPIN_CODE' old_value = |{ <ls_delete>-zopin_code }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zops IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPS' old_value = |{ <ls_delete>-zops }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zopoofice IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPOOFICE' old_value = |{ <ls_delete>-zopoofice }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zophone_no IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOPHONE_NO' old_value = |{ <ls_delete>-zophone_no }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zoemail IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZOEMAIL' old_value = |{ <ls_delete>-zoemail }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zernam IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZERNAM' old_value = |{ <ls_delete>-zernam }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zerdat IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZERDAT' old_value = |{ <ls_delete>-zerdat }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-ztime IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZTIME' old_value = |{ <ls_delete>-ztime }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zpoststatus IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZPOSTSTATUS' old_value = |{ <ls_delete>-zpoststatus }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-boolean IS NOT INITIAL.
              APPEND VALUE #( field_name = 'BOOLEAN' old_value = |{ <ls_delete>-boolean }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-attachment IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ATTACHMENT' old_value = |{ <ls_delete>-attachment }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-mimetype IS NOT INITIAL.
              APPEND VALUE #( field_name = 'MIMETYPE' old_value = |{ <ls_delete>-mimetype }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-filename IS NOT INITIAL.
              APPEND VALUE #( field_name = 'FILENAME' old_value = |{ <ls_delete>-filename }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-ppattachment IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PPATTACHMENT' old_value = |{ <ls_delete>-ppattachment }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-ppmimetype IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PPMIMETYPE' old_value = |{ <ls_delete>-ppmimetype }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-ppfilename IS NOT INITIAL.
              APPEND VALUE #( field_name = 'PPFILENAME' old_value = |{ <ls_delete>-ppfilename }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcreatedby IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCREATEDBY' old_value = |{ <ls_delete>-zcreatedby }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zcreatedat IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCREATEDAT' old_value = |{ <ls_delete>-zcreatedat }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zchngdby IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZCHNGDBY' old_value = |{ <ls_delete>-zchngdby }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zlcllastchanged IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLCLLASTCHANGED' old_value = |{ <ls_delete>-zlcllastchanged }| new_value = '' ) TO lt_field_changes.
            ENDIF.
            IF <ls_delete>-zlastchanged IS NOT INITIAL.
              APPEND VALUE #( field_name = 'ZLASTCHANGED' old_value = |{ <ls_delete>-zlastchanged }| new_value = '' ) TO lt_field_changes.
            ENDIF.



*            CLEAR: LT_FIELD_CHANGES.
*            IF <LS_DELETE>-ZFNAME IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZFNAME' OLD_VALUE = |{ <LS_DELETE>-ZFNAME }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZLNAME IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZLNAME' OLD_VALUE = |{ <LS_DELETE>-ZLNAME }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZMOB IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZMOB' OLD_VALUE = |{ <LS_DELETE>-ZMOB }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZEMAIL IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZEMAIL' OLD_VALUE = |{ <LS_DELETE>-ZEMAIL }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZSTR_ADR IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZSTR_ADR' OLD_VALUE = |{ <LS_DELETE>-ZSTR_ADR }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZCITY IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZCITY' OLD_VALUE = |{ <LS_DELETE>-ZCITY }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZPIN_CODE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZPIN_CODE' OLD_VALUE = |{ <LS_DELETE>-ZPIN_CODE }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZAGE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZAGE' OLD_VALUE = |{ <LS_DELETE>-ZAGE }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZGENDER IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZGENDER' OLD_VALUE = |{ <LS_DELETE>-ZGENDER }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZPATTYPE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZPATTYPE' OLD_VALUE = |{ <LS_DELETE>-ZPATTYPE }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            " Add more fields as needed...

            " Create field-level log entries
            lt_current_field_logs = me->create_field_log_entries(
              iv_patient_id     = |{ <ls_delete>-zpatient_id }|
              iv_operation      = 'DELETE'
              iv_session_id     = lv_session_id
              iv_log_id         = lv_log_id
              it_field_changes  = lt_field_changes
            ).
            APPEND LINES OF lt_current_field_logs TO lt_field_log.
*            APPEND LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH cx_number_ranges INTO lx_error.
*            MESSAGE e001(zpatient) WITH 'Error getting log ID:' lx_error->get_text( ).

        ENDTRY.

      ENDLOOP.

    ENDIF.

    "===========================================================================
    " INSERT ALL LOG ENTRIES
    "===========================================================================
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""comment for now
*    " Insert complete log entries
    IF lt_complete_log IS NOT INITIAL.
      INSERT zpatient_reg_log FROM TABLE @lt_complete_log.
      IF sy-subrc <> 0.
*        MESSAGE E002(ZPATIENT) WITH 'Error inserting complete logs'.
      ENDIF.
    ENDIF.

    " Insert field-level log entries
    IF lt_field_log IS NOT INITIAL.
      INSERT zpat_field_log FROM TABLE @lt_field_log.
      IF sy-subrc <> 0.
*        MESSAGE E003(ZPATIENT) WITH 'Error inserting field logs'.
      ENDIF.
    ENDIF.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  ENDMETHOD.

  METHOD get_next_log_id.
    " Get next number from number range

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZNR_PATREG'.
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
        rv_log_id = |{ lv_number }|.

      CATCH cx_number_ranges INTO DATA(lr_error).
        DATA(lr_error_ltxt) =  lr_error->get_longtext(  ).
        DATA(lr_error_txt) =  lr_error->get_text(  ).

    ENDTRY.

  ENDMETHOD.

  METHOD get_session_id.
    " Generate unique session ID for grouping related changes
    DATA: lo_system_uuid TYPE REF TO if_system_uuid,
          lv_uuid_x16    TYPE sysuuid_x16,
          lo_exception   TYPE REF TO cx_uuid_error.

    lo_system_uuid = cl_uuid_factory=>create_system_uuid( ).

    TRY.
        lv_uuid_x16 = lo_system_uuid->create_uuid_x16( ).
      CATCH cx_uuid_error INTO lo_exception.
*        MESSAGE lo_exception->get_text( ) TYPE 'E'.
    ENDTRY.

  ENDMETHOD.

  METHOD compare_records.
    " Compare old and new records to find changed fields

    FIELD-SYMBOLS: <ls_old> TYPE zpatient_reg,
                   <ls_new> TYPE zpatient_reg.

    ASSIGN ir_old_record->* TO <ls_old>.
    ASSIGN ir_new_record->* TO <ls_new>.

    IF <ls_old> IS ASSIGNED AND <ls_new> IS ASSIGNED.

      " Compare each significant field - Add all fields you want to track

      IF <ls_old>-zpatient_id <> <ls_new>-zpatient_id.
        APPEND VALUE #( field_name = 'ZPATIENT_ID' old_value = |{ <ls_old>-zpatient_id }| new_value = |{ <ls_new>-zpatient_id }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-externalcustomer <> <ls_new>-externalcustomer.
        APPEND VALUE #( field_name = 'EXTERNALCUSTOMER' old_value = |{ <ls_old>-externalcustomer }| new_value = |{ <ls_new>-externalcustomer }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-customerid <> <ls_new>-customerid.
        APPEND VALUE #( field_name = 'CUSTOMERID' old_value = |{ <ls_old>-customerid }| new_value = |{ <ls_new>-customerid }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zloc_detl <> <ls_new>-zloc_detl.
        APPEND VALUE #( field_name = 'ZLOC_DETL' old_value = |{ <ls_old>-zloc_detl }| new_value = |{ <ls_new>-zloc_detl }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zvalid_from <> <ls_new>-zvalid_from.
        APPEND VALUE #( field_name = 'ZVALID_FROM' old_value = |{ <ls_old>-zvalid_from }| new_value = |{ <ls_new>-zvalid_from }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zvalid_to <> <ls_new>-zvalid_to.
        APPEND VALUE #( field_name = 'ZVALID_TO' old_value = |{ <ls_old>-zvalid_to }| new_value = |{ <ls_new>-zvalid_to }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-ztitle <> <ls_new>-ztitle.
        APPEND VALUE #( field_name = 'ZTITLE' old_value = |{ <ls_old>-ztitle }| new_value = |{ <ls_new>-ztitle }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zfname <> <ls_new>-zfname.
        APPEND VALUE #( field_name = 'ZFNAME' old_value = |{ <ls_old>-zfname }| new_value = |{ <ls_new>-zfname }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zmname <> <ls_new>-zmname.
        APPEND VALUE #( field_name = 'ZMNAME' old_value = |{ <ls_old>-zmname }| new_value = |{ <ls_new>-zmname }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zlname <> <ls_new>-zlname.
        APPEND VALUE #( field_name = 'ZLNAME' old_value = |{ <ls_old>-zlname }| new_value = |{ <ls_new>-zlname }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-concatenated_name <> <ls_new>-concatenated_name.
        APPEND VALUE #( field_name = 'CONCATENATED_NAME' old_value = |{ <ls_old>-concatenated_name }| new_value = |{ <ls_new>-concatenated_name }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-concatenated_add <> <ls_new>-concatenated_add.
        APPEND VALUE #( field_name = 'CONCATENATED_ADD' old_value = |{ <ls_old>-concatenated_add }| new_value = |{ <ls_new>-concatenated_add }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zmarital_status <> <ls_new>-zmarital_status.
        APPEND VALUE #( field_name = 'ZMARITAL_STATUS' old_value = |{ <ls_old>-zmarital_status }| new_value = |{ <ls_new>-zmarital_status }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zreligion <> <ls_new>-zreligion.
        APPEND VALUE #( field_name = 'ZRELIGION' old_value = |{ <ls_old>-zreligion }| new_value = |{ <ls_new>-zreligion }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zdob <> <ls_new>-zdob.
        APPEND VALUE #( field_name = 'ZDOB' old_value = |{ <ls_old>-zdob }| new_value = |{ <ls_new>-zdob }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zaccu_dob <> <ls_new>-zaccu_dob.
        APPEND VALUE #( field_name = 'ZACCU_DOB' old_value = |{ <ls_old>-zaccu_dob }| new_value = |{ <ls_new>-zaccu_dob }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zage <> <ls_new>-zage.
        APPEND VALUE #( field_name = 'ZAGE' old_value = |{ <ls_old>-zage }| new_value = |{ <ls_new>-zage }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zage_unit <> <ls_new>-zage_unit.
        APPEND VALUE #( field_name = 'ZAGE_UNIT' old_value = |{ <ls_old>-zage_unit }| new_value = |{ <ls_new>-zage_unit }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zethnicity <> <ls_new>-zethnicity.
        APPEND VALUE #( field_name = 'ZETHNICITY' old_value = |{ <ls_old>-zethnicity }| new_value = |{ <ls_new>-zethnicity }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zblood_grp <> <ls_new>-zblood_grp.
        APPEND VALUE #( field_name = 'ZBLOOD_GRP' old_value = |{ <ls_old>-zblood_grp }| new_value = |{ <ls_new>-zblood_grp }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zgender <> <ls_new>-zgender.
        APPEND VALUE #( field_name = 'ZGENDER' old_value = |{ <ls_old>-zgender }| new_value = |{ <ls_new>-zgender }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zpattype <> <ls_new>-zpattype.
        APPEND VALUE #( field_name = 'ZPATTYPE' old_value = |{ <ls_old>-zpattype }| new_value = |{ <ls_new>-zpattype }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcountry <> <ls_new>-zcountry.
        APPEND VALUE #( field_name = 'ZCOUNTRY' old_value = |{ <ls_old>-zcountry }| new_value = |{ <ls_new>-zcountry }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zaadhar_no <> <ls_new>-zaadhar_no.
        APPEND VALUE #( field_name = 'ZAADHAR_NO' old_value = |{ <ls_old>-zaadhar_no }| new_value = |{ <ls_new>-zaadhar_no }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zpassport <> <ls_new>-zpassport.
        APPEND VALUE #( field_name = 'ZPASSPORT' old_value = |{ <ls_old>-zpassport }| new_value = |{ <ls_new>-zpassport }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcard_assgn <> <ls_new>-zcard_assgn.
        APPEND VALUE #( field_name = 'ZCARD_ASSGN' old_value = |{ <ls_old>-zcard_assgn }| new_value = |{ <ls_new>-zcard_assgn }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zreg_typ <> <ls_new>-zreg_typ.
        APPEND VALUE #( field_name = 'ZREG_TYP' old_value = |{ <ls_old>-zreg_typ }| new_value = |{ <ls_new>-zreg_typ }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zstr_adr <> <ls_new>-zstr_adr.
        APPEND VALUE #( field_name = 'ZSTR_ADR' old_value = |{ <ls_old>-zstr_adr }| new_value = |{ <ls_new>-zstr_adr }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zlocality <> <ls_new>-zlocality.
        APPEND VALUE #( field_name = 'ZLOCALITY' old_value = |{ <ls_old>-zlocality }| new_value = |{ <ls_new>-zlocality }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcity <> <ls_new>-zcity.
        APPEND VALUE #( field_name = 'ZCITY' old_value = |{ <ls_old>-zcity }| new_value = |{ <ls_new>-zcity }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zpin_code <> <ls_new>-zpin_code.
        APPEND VALUE #( field_name = 'ZPIN_CODE' old_value = |{ <ls_old>-zpin_code }| new_value = |{ <ls_new>-zpin_code }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-district <> <ls_new>-district.
        APPEND VALUE #( field_name = 'DISTRICT' old_value = |{ <ls_old>-district }| new_value = |{ <ls_new>-district }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-provience <> <ls_new>-provience.
        APPEND VALUE #( field_name = 'PROVIENCE' old_value = |{ <ls_old>-provience }| new_value = |{ <ls_new>-provience }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zps <> <ls_new>-zps.
        APPEND VALUE #( field_name = 'ZPS' old_value = |{ <ls_old>-zps }| new_value = |{ <ls_new>-zps }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zpoofice <> <ls_new>-zpoofice.
        APPEND VALUE #( field_name = 'ZPOOFICE' old_value = |{ <ls_old>-zpoofice }| new_value = |{ <ls_new>-zpoofice }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zmob <> <ls_new>-zmob.
        APPEND VALUE #( field_name = 'ZMOB' old_value = |{ <ls_old>-zmob }| new_value = |{ <ls_new>-zmob }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zmob2 <> <ls_new>-zmob2.
        APPEND VALUE #( field_name = 'ZMOB2' old_value = |{ <ls_old>-zmob2 }| new_value = |{ <ls_new>-zmob2 }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zemail <> <ls_new>-zemail.
        APPEND VALUE #( field_name = 'ZEMAIL' old_value = |{ <ls_old>-zemail }| new_value = |{ <ls_new>-zemail }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-ziscontaddr <> <ls_new>-ziscontaddr.
        APPEND VALUE #( field_name = 'ZISCONTADDR' old_value = |{ <ls_old>-ziscontaddr }| new_value = |{ <ls_new>-ziscontaddr }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcstr_adr <> <ls_new>-zcstr_adr.
        APPEND VALUE #( field_name = 'ZCSTR_ADR' old_value = |{ <ls_old>-zcstr_adr }| new_value = |{ <ls_new>-zcstr_adr }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zclocality <> <ls_new>-zclocality.
        APPEND VALUE #( field_name = 'ZCLOCALITY' old_value = |{ <ls_old>-zclocality }| new_value = |{ <ls_new>-zclocality }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zccity <> <ls_new>-zccity.
        APPEND VALUE #( field_name = 'ZCCITY' old_value = |{ <ls_old>-zccity }| new_value = |{ <ls_new>-zccity }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcpin_code <> <ls_new>-zcpin_code.
        APPEND VALUE #( field_name = 'ZCPIN_CODE' old_value = |{ <ls_old>-zcpin_code }| new_value = |{ <ls_new>-zcpin_code }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcps <> <ls_new>-zcps.
        APPEND VALUE #( field_name = 'ZCPS' old_value = |{ <ls_old>-zcps }| new_value = |{ <ls_new>-zcps }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcpoofice <> <ls_new>-zcpoofice.
        APPEND VALUE #( field_name = 'ZCPOOFICE' old_value = |{ <ls_old>-zcpoofice }| new_value = |{ <ls_new>-zcpoofice }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcphone_no <> <ls_new>-zcphone_no.
        APPEND VALUE #( field_name = 'ZCPHONE_NO' old_value = |{ <ls_old>-zcphone_no }| new_value = |{ <ls_new>-zcphone_no }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zcemail <> <ls_new>-zcemail.
        APPEND VALUE #( field_name = 'ZCEMAIL' old_value = |{ <ls_old>-zcemail }| new_value = |{ <ls_new>-zcemail }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zisofcaddr <> <ls_new>-zisofcaddr.
        APPEND VALUE #( field_name = 'ZISOFCADDR' old_value = |{ <ls_old>-zisofcaddr }| new_value = |{ <ls_new>-zisofcaddr }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zostr_adr <> <ls_new>-zostr_adr.
        APPEND VALUE #( field_name = 'ZOSTR_ADR' old_value = |{ <ls_old>-zostr_adr }| new_value = |{ <ls_new>-zostr_adr }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zolocality <> <ls_new>-zolocality.
        APPEND VALUE #( field_name = 'ZOLOCALITY' old_value = |{ <ls_old>-zolocality }| new_value = |{ <ls_new>-zolocality }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zocity <> <ls_new>-zocity.
        APPEND VALUE #( field_name = 'ZOCITY' old_value = |{ <ls_old>-zocity }| new_value = |{ <ls_new>-zocity }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zopin_code <> <ls_new>-zopin_code.
        APPEND VALUE #( field_name = 'ZOPIN_CODE' old_value = |{ <ls_old>-zopin_code }| new_value = |{ <ls_new>-zopin_code }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zops <> <ls_new>-zops.
        APPEND VALUE #( field_name = 'ZOPS' old_value = |{ <ls_old>-zops }| new_value = |{ <ls_new>-zops }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zopoofice <> <ls_new>-zopoofice.
        APPEND VALUE #( field_name = 'ZOPOOFICE' old_value = |{ <ls_old>-zopoofice }| new_value = |{ <ls_new>-zopoofice }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zophone_no <> <ls_new>-zophone_no.
        APPEND VALUE #( field_name = 'ZOPHONE_NO' old_value = |{ <ls_old>-zophone_no }| new_value = |{ <ls_new>-zophone_no }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zoemail <> <ls_new>-zoemail.
        APPEND VALUE #( field_name = 'ZOEMAIL' old_value = |{ <ls_old>-zoemail }| new_value = |{ <ls_new>-zoemail }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zernam <> <ls_new>-zernam.
        APPEND VALUE #( field_name = 'ZERNAM' old_value = |{ <ls_old>-zernam }| new_value = |{ <ls_new>-zernam }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zerdat <> <ls_new>-zerdat.
        APPEND VALUE #( field_name = 'ZERDAT' old_value = |{ <ls_old>-zerdat }| new_value = |{ <ls_new>-zerdat }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-ztime <> <ls_new>-ztime.
        APPEND VALUE #( field_name = 'ZTIME' old_value = |{ <ls_old>-ztime }| new_value = |{ <ls_new>-ztime }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-zpoststatus <> <ls_new>-zpoststatus.
        APPEND VALUE #( field_name = 'ZPOSTSTATUS' old_value = |{ <ls_old>-zpoststatus }| new_value = |{ <ls_new>-zpoststatus }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-boolean <> <ls_new>-boolean.
        APPEND VALUE #( field_name = 'BOOLEAN' old_value = |{ <ls_old>-boolean }| new_value = |{ <ls_new>-boolean }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-attachment <> <ls_new>-attachment.
        APPEND VALUE #( field_name = 'ATTACHMENT' old_value = |{ <ls_old>-attachment }| new_value = |{ <ls_new>-attachment }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-mimetype <> <ls_new>-mimetype.
        APPEND VALUE #( field_name = 'MIMETYPE' old_value = |{ <ls_old>-mimetype }| new_value = |{ <ls_new>-mimetype }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-filename <> <ls_new>-filename.
        APPEND VALUE #( field_name = 'FILENAME' old_value = |{ <ls_old>-filename }| new_value = |{ <ls_new>-filename }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-ppattachment <> <ls_new>-ppattachment.
        APPEND VALUE #( field_name = 'PPATTACHMENT' old_value = |{ <ls_old>-ppattachment }| new_value = |{ <ls_new>-ppattachment }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-ppmimetype <> <ls_new>-ppmimetype.
        APPEND VALUE #( field_name = 'PPMIMETYPE' old_value = |{ <ls_old>-ppmimetype }| new_value = |{ <ls_new>-ppmimetype }| ) TO rt_changes.
      ENDIF.
      IF <ls_old>-ppfilename <> <ls_new>-ppfilename.
        APPEND VALUE #( field_name = 'PPFILENAME' old_value = |{ <ls_old>-ppfilename }| new_value = |{ <ls_new>-ppfilename }| ) TO rt_changes.
      ENDIF.
*      IF <LS_OLD>-ZCREATEDBY <> <LS_NEW>-ZCREATEDBY.
*        APPEND VALUE #( FIELD_NAME = 'ZCREATEDBY' OLD_VALUE = |{ <LS_OLD>-ZCREATEDBY }| NEW_VALUE = |{ <LS_NEW>-ZCREATEDBY }| ) TO RT_CHANGES.
*      ENDIF.
*      IF <LS_OLD>-ZCREATEDAT <> <LS_NEW>-ZCREATEDAT.
*        APPEND VALUE #( FIELD_NAME = 'ZCREATEDAT' OLD_VALUE = |{ <LS_OLD>-ZCREATEDAT }| NEW_VALUE = |{ <LS_NEW>-ZCREATEDAT }| ) TO RT_CHANGES.
*      ENDIF.
*      IF <LS_OLD>-ZCHNGDBY <> <LS_NEW>-ZCHNGDBY.
*        APPEND VALUE #( FIELD_NAME = 'ZCHNGDBY' OLD_VALUE = |{ <LS_OLD>-ZCHNGDBY }| NEW_VALUE = |{ <LS_NEW>-ZCHNGDBY }| ) TO RT_CHANGES.
*      ENDIF.
*      IF <LS_OLD>-ZLCLLASTCHANGED <> <LS_NEW>-ZLCLLASTCHANGED.
*        APPEND VALUE #( FIELD_NAME = 'ZLCLLASTCHANGED' OLD_VALUE = |{ <LS_OLD>-ZLCLLASTCHANGED }| NEW_VALUE = |{ <LS_NEW>-ZLCLLASTCHANGED }| ) TO RT_CHANGES.
*      ENDIF.
*      IF <LS_OLD>-ZLASTCHANGED <> <LS_NEW>-ZLASTCHANGED.
*        APPEND VALUE #( FIELD_NAME = 'ZLASTCHANGED' OLD_VALUE = |{ <LS_OLD>-ZLASTCHANGED }| NEW_VALUE = |{ <LS_NEW>-ZLASTCHANGED }| ) TO RT_CHANGES.
*      ENDIF.



*      " Basic Information
*      IF <LS_OLD>-ZFNAME <> <LS_NEW>-ZFNAME.
*        APPEND VALUE #( FIELD_NAME = 'ZFNAME' OLD_VALUE = |{ <LS_OLD>-ZFNAME }| NEW_VALUE = |{ <LS_NEW>-ZFNAME }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZMNAME <> <LS_NEW>-ZMNAME.
*        APPEND VALUE #( FIELD_NAME = 'ZMNAME' OLD_VALUE = |{ <LS_OLD>-ZMNAME }| NEW_VALUE = |{ <LS_NEW>-ZMNAME }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZLNAME <> <LS_NEW>-ZLNAME.
*        APPEND VALUE #( FIELD_NAME = 'ZLNAME' OLD_VALUE = |{ <LS_OLD>-ZLNAME }| NEW_VALUE = |{ <LS_NEW>-ZLNAME }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZTITLE <> <LS_NEW>-ZTITLE.
*        APPEND VALUE #( FIELD_NAME = 'ZTITLE' OLD_VALUE = |{ <LS_OLD>-ZTITLE }| NEW_VALUE = |{ <LS_NEW>-ZTITLE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZGENDER <> <LS_NEW>-ZGENDER.
*        APPEND VALUE #( FIELD_NAME = 'ZGENDER' OLD_VALUE = |{ <LS_OLD>-ZGENDER }| NEW_VALUE = |{ <LS_NEW>-ZGENDER }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZDOB <> <LS_NEW>-ZDOB.
*        APPEND VALUE #( FIELD_NAME = 'ZDOB' OLD_VALUE = |{ <LS_OLD>-ZDOB }| NEW_VALUE = |{ <LS_NEW>-ZDOB }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZAGE <> <LS_NEW>-ZAGE.
*        APPEND VALUE #( FIELD_NAME = 'ZAGE' OLD_VALUE = |{ <LS_OLD>-ZAGE }| NEW_VALUE = |{ <LS_NEW>-ZAGE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZAGE_UNIT <> <LS_NEW>-ZAGE_UNIT.
*        APPEND VALUE #( FIELD_NAME = 'ZAGE_UNIT' OLD_VALUE = |{ <LS_OLD>-ZAGE_UNIT }| NEW_VALUE = |{ <LS_NEW>-ZAGE_UNIT }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZRELIGION <> <LS_NEW>-ZRELIGION.
*        APPEND VALUE #( FIELD_NAME = 'ZRELIGION' OLD_VALUE = |{ <LS_OLD>-ZRELIGION }| NEW_VALUE = |{ <LS_NEW>-ZRELIGION }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZMARITAL_STATUS <> <LS_NEW>-ZMARITAL_STATUS.
*        APPEND VALUE #( FIELD_NAME = 'ZMARITAL_STATUS' OLD_VALUE = |{ <LS_OLD>-ZMARITAL_STATUS }| NEW_VALUE = |{ <LS_NEW>-ZMARITAL_STATUS }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Contact Information
*      IF <LS_OLD>-ZMOB <> <LS_NEW>-ZMOB.
*        APPEND VALUE #( FIELD_NAME = 'ZMOB' OLD_VALUE = |{ <LS_OLD>-ZMOB }| NEW_VALUE = |{ <LS_NEW>-ZMOB }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZMOB2 <> <LS_NEW>-ZMOB2.
*        APPEND VALUE #( FIELD_NAME = 'ZMOB2' OLD_VALUE = |{ <LS_OLD>-ZMOB2 }| NEW_VALUE = |{ <LS_NEW>-ZMOB2 }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZEMAIL <> <LS_NEW>-ZEMAIL.
*        APPEND VALUE #( FIELD_NAME = 'ZEMAIL' OLD_VALUE = |{ <LS_OLD>-ZEMAIL }| NEW_VALUE = |{ <LS_NEW>-ZEMAIL }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Address Information
*      IF <LS_OLD>-ZSTR_ADR <> <LS_NEW>-ZSTR_ADR.
*        APPEND VALUE #( FIELD_NAME = 'ZSTR_ADR' OLD_VALUE = |{ <LS_OLD>-ZSTR_ADR }| NEW_VALUE = |{ <LS_NEW>-ZSTR_ADR }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZLOCALITY <> <LS_NEW>-ZLOCALITY.
*        APPEND VALUE #( FIELD_NAME = 'ZLOCALITY' OLD_VALUE = |{ <LS_OLD>-ZLOCALITY }| NEW_VALUE = |{ <LS_NEW>-ZLOCALITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCITY <> <LS_NEW>-ZCITY.
*        APPEND VALUE #( FIELD_NAME = 'ZCITY' OLD_VALUE = |{ <LS_OLD>-ZCITY }| NEW_VALUE = |{ <LS_NEW>-ZCITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZPIN_CODE <> <LS_NEW>-ZPIN_CODE.
*        APPEND VALUE #( FIELD_NAME = 'ZPIN_CODE' OLD_VALUE = |{ <LS_OLD>-ZPIN_CODE }| NEW_VALUE = |{ <LS_NEW>-ZPIN_CODE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-DISTRICT <> <LS_NEW>-DISTRICT.
*        APPEND VALUE #( FIELD_NAME = 'DISTRICT' OLD_VALUE = |{ <LS_OLD>-DISTRICT }| NEW_VALUE = |{ <LS_NEW>-DISTRICT }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-PROVIENCE <> <LS_NEW>-PROVIENCE.
*        APPEND VALUE #( FIELD_NAME = 'PROVIENCE' OLD_VALUE = |{ <LS_OLD>-PROVIENCE }| NEW_VALUE = |{ <LS_NEW>-PROVIENCE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZPS <> <LS_NEW>-ZPS.
*        APPEND VALUE #( FIELD_NAME = 'ZPS' OLD_VALUE = |{ <LS_OLD>-ZPS }| NEW_VALUE = |{ <LS_NEW>-ZPS }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZPOOFICE <> <LS_NEW>-ZPOOFICE.
*        APPEND VALUE #( FIELD_NAME = 'ZPOOFICE' OLD_VALUE = |{ <LS_OLD>-ZPOOFICE }| NEW_VALUE = |{ <LS_NEW>-ZPOOFICE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Contact Address
*      IF <LS_OLD>-ZCSTR_ADR <> <LS_NEW>-ZCSTR_ADR.
*        APPEND VALUE #( FIELD_NAME = 'ZCSTR_ADR' OLD_VALUE = |{ <LS_OLD>-ZCSTR_ADR }| NEW_VALUE = |{ <LS_NEW>-ZCSTR_ADR }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCLOCALITY <> <LS_NEW>-ZCLOCALITY.
*        APPEND VALUE #( FIELD_NAME = 'ZCLOCALITY' OLD_VALUE = |{ <LS_OLD>-ZCLOCALITY }| NEW_VALUE = |{ <LS_NEW>-ZCLOCALITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCCITY <> <LS_NEW>-ZCCITY.
*        APPEND VALUE #( FIELD_NAME = 'ZCCITY' OLD_VALUE = |{ <LS_OLD>-ZCCITY }| NEW_VALUE = |{ <LS_NEW>-ZCCITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCPIN_CODE <> <LS_NEW>-ZCPIN_CODE.
*        APPEND VALUE #( FIELD_NAME = 'ZCPIN_CODE' OLD_VALUE = |{ <LS_OLD>-ZCPIN_CODE }| NEW_VALUE = |{ <LS_NEW>-ZCPIN_CODE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCPS <> <LS_NEW>-ZCPS.
*        APPEND VALUE #( FIELD_NAME = 'ZCPS' OLD_VALUE = |{ <LS_OLD>-ZCPS }| NEW_VALUE = |{ <LS_NEW>-ZCPS }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCPOOFICE <> <LS_NEW>-ZCPOOFICE.
*        APPEND VALUE #( FIELD_NAME = 'ZCPOOFICE' OLD_VALUE = |{ <LS_OLD>-ZCPOOFICE }| NEW_VALUE = |{ <LS_NEW>-ZCPOOFICE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCPHONE_NO <> <LS_NEW>-ZCPHONE_NO.
*        APPEND VALUE #( FIELD_NAME = 'ZCPHONE_NO' OLD_VALUE = |{ <LS_OLD>-ZCPHONE_NO }| NEW_VALUE = |{ <LS_NEW>-ZCPHONE_NO }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCEMAIL <> <LS_NEW>-ZCEMAIL.
*        APPEND VALUE #( FIELD_NAME = 'ZCEMAIL' OLD_VALUE = |{ <LS_OLD>-ZCEMAIL }| NEW_VALUE = |{ <LS_NEW>-ZCEMAIL }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Office Address
*      IF <LS_OLD>-ZOSTR_ADR <> <LS_NEW>-ZOSTR_ADR.
*        APPEND VALUE #( FIELD_NAME = 'ZOSTR_ADR' OLD_VALUE = |{ <LS_OLD>-ZOSTR_ADR }| NEW_VALUE = |{ <LS_NEW>-ZOSTR_ADR }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOLOCALITY <> <LS_NEW>-ZOLOCALITY.
*        APPEND VALUE #( FIELD_NAME = 'ZOLOCALITY' OLD_VALUE = |{ <LS_OLD>-ZOLOCALITY }| NEW_VALUE = |{ <LS_NEW>-ZOLOCALITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOCITY <> <LS_NEW>-ZOCITY.
*        APPEND VALUE #( FIELD_NAME = 'ZOCITY' OLD_VALUE = |{ <LS_OLD>-ZOCITY }| NEW_VALUE = |{ <LS_NEW>-ZOCITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOPIN_CODE <> <LS_NEW>-ZOPIN_CODE.
*        APPEND VALUE #( FIELD_NAME = 'ZOPIN_CODE' OLD_VALUE = |{ <LS_OLD>-ZOPIN_CODE }| NEW_VALUE = |{ <LS_NEW>-ZOPIN_CODE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOPS <> <LS_NEW>-ZOPS.
*        APPEND VALUE #( FIELD_NAME = 'ZOPS' OLD_VALUE = |{ <LS_OLD>-ZOPS }| NEW_VALUE = |{ <LS_NEW>-ZOPS }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOPOOFICE <> <LS_NEW>-ZOPOOFICE.
*        APPEND VALUE #( FIELD_NAME = 'ZOPOOFICE' OLD_VALUE = |{ <LS_OLD>-ZOPOOFICE }| NEW_VALUE = |{ <LS_NEW>-ZOPOOFICE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOPHONE_NO <> <LS_NEW>-ZOPHONE_NO.
*        APPEND VALUE #( FIELD_NAME = 'ZOPHONE_NO' OLD_VALUE = |{ <LS_OLD>-ZOPHONE_NO }| NEW_VALUE = |{ <LS_NEW>-ZOPHONE_NO }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZOEMAIL <> <LS_NEW>-ZOEMAIL.
*        APPEND VALUE #( FIELD_NAME = 'ZOEMAIL' OLD_VALUE = |{ <LS_OLD>-ZOEMAIL }| NEW_VALUE = |{ <LS_NEW>-ZOEMAIL }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Patient Type and Registration
*      IF <LS_OLD>-ZPATTYPE <> <LS_NEW>-ZPATTYPE.
*        APPEND VALUE #( FIELD_NAME = 'ZPATTYPE' OLD_VALUE = |{ <LS_OLD>-ZPATTYPE }| NEW_VALUE = |{ <LS_NEW>-ZPATTYPE }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZREG_TYP <> <LS_NEW>-ZREG_TYP.
*        APPEND VALUE #( FIELD_NAME = 'ZREG_TYP' OLD_VALUE = |{ <LS_OLD>-ZREG_TYP }| NEW_VALUE = |{ <LS_NEW>-ZREG_TYP }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCOUNTRY <> <LS_NEW>-ZCOUNTRY.
*        APPEND VALUE #( FIELD_NAME = 'ZCOUNTRY' OLD_VALUE = |{ <LS_OLD>-ZCOUNTRY }| NEW_VALUE = |{ <LS_NEW>-ZCOUNTRY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " ID Documents
*      IF <LS_OLD>-ZAADHAR_NO <> <LS_NEW>-ZAADHAR_NO.
*        APPEND VALUE #( FIELD_NAME = 'ZAADHAR_NO' OLD_VALUE = |{ <LS_OLD>-ZAADHAR_NO }| NEW_VALUE = |{ <LS_NEW>-ZAADHAR_NO }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZPASSPORT <> <LS_NEW>-ZPASSPORT.
*        APPEND VALUE #( FIELD_NAME = 'ZPASSPORT' OLD_VALUE = |{ <LS_OLD>-ZPASSPORT }| NEW_VALUE = |{ <LS_NEW>-ZPASSPORT }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Medical Information
*      IF <LS_OLD>-ZBLOOD_GRP <> <LS_NEW>-ZBLOOD_GRP.
*        APPEND VALUE #( FIELD_NAME = 'ZBLOOD_GRP' OLD_VALUE = |{ <LS_OLD>-ZBLOOD_GRP }| NEW_VALUE = |{ <LS_NEW>-ZBLOOD_GRP }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZETHNICITY <> <LS_NEW>-ZETHNICITY.
*        APPEND VALUE #( FIELD_NAME = 'ZETHNICITY' OLD_VALUE = |{ <LS_OLD>-ZETHNICITY }| NEW_VALUE = |{ <LS_NEW>-ZETHNICITY }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Boolean Fields
*      IF <LS_OLD>-ZACCU_DOB <> <LS_NEW>-ZACCU_DOB.
*        APPEND VALUE #( FIELD_NAME = 'ZACCU_DOB' OLD_VALUE = |{ <LS_OLD>-ZACCU_DOB }| NEW_VALUE = |{ <LS_NEW>-ZACCU_DOB }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZISCONTADDR <> <LS_NEW>-ZISCONTADDR.
*        APPEND VALUE #( FIELD_NAME = 'ZISCONTADDR' OLD_VALUE = |{ <LS_OLD>-ZISCONTADDR }| NEW_VALUE = |{ <LS_NEW>-ZISCONTADDR }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZISOFCADDR <> <LS_NEW>-ZISOFCADDR.
*        APPEND VALUE #( FIELD_NAME = 'ZISOFCADDR' OLD_VALUE = |{ <LS_OLD>-ZISOFCADDR }| NEW_VALUE = |{ <LS_NEW>-ZISOFCADDR }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-BOOLEAN <> <LS_NEW>-BOOLEAN.
*        APPEND VALUE #( FIELD_NAME = 'BOOLEAN' OLD_VALUE = |{ <LS_OLD>-BOOLEAN }| NEW_VALUE = |{ <LS_NEW>-BOOLEAN }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Status Fields
*      IF <LS_OLD>-ZPOSTSTATUS <> <LS_NEW>-ZPOSTSTATUS.
*        APPEND VALUE #( FIELD_NAME = 'ZPOSTSTATUS' OLD_VALUE = |{ <LS_OLD>-ZPOSTSTATUS }| NEW_VALUE = |{ <LS_NEW>-ZPOSTSTATUS }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZCARD_ASSGN <> <LS_NEW>-ZCARD_ASSGN.
*        APPEND VALUE #( FIELD_NAME = 'ZCARD_ASSGN' OLD_VALUE = |{ <LS_OLD>-ZCARD_ASSGN }| NEW_VALUE = |{ <LS_NEW>-ZCARD_ASSGN }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Date Fields
*      IF <LS_OLD>-ZVALID_FROM <> <LS_NEW>-ZVALID_FROM.
*        APPEND VALUE #( FIELD_NAME = 'ZVALID_FROM' OLD_VALUE = |{ <LS_OLD>-ZVALID_FROM }| NEW_VALUE = |{ <LS_NEW>-ZVALID_FROM }| ) TO RT_CHANGES.
*      ENDIF.
*
*      IF <LS_OLD>-ZVALID_TO <> <LS_NEW>-ZVALID_TO.
*        APPEND VALUE #( FIELD_NAME = 'ZVALID_TO' OLD_VALUE = |{ <LS_OLD>-ZVALID_TO }| NEW_VALUE = |{ <LS_NEW>-ZVALID_TO }| ) TO RT_CHANGES.
*      ENDIF.
*
*      " Additional fields can be added here as needed...

    ENDIF.

  ENDMETHOD.

  METHOD create_complete_log_entry.
    " Create a complete log entry from the data reference

    FIELD-SYMBOLS: <ls_source> TYPE any.

    " Initialize log entry with basic info
    rs_log-client = sy-mandt.
    rs_log-zpatient_id = iv_patient_id.
    rs_log-changing_operation = iv_operation.
    rs_log-session_id = iv_session_id.
    rs_log-change_count = iv_change_count.

    " Copy data from source using field symbols
    ASSIGN ir_data->* TO <ls_source>.
    IF <ls_source> IS ASSIGNED.
      MOVE-CORRESPONDING <ls_source> TO rs_log.
    ENDIF.

  ENDMETHOD.

  METHOD create_field_log_entries.
    " Create field-level log entries

    DATA: ls_field_log TYPE zpat_field_log,
          lt_field_log TYPE STANDARD TABLE OF zpat_field_log,
          lv_timestamp TYPE tzntstmps.

    GET TIME STAMP FIELD lv_timestamp.

    LOOP AT it_field_changes INTO DATA(ls_change).

      CLEAR: ls_field_log.

      ls_field_log-client = sy-mandt.
      ls_field_log-logid = iv_log_id.
      ls_field_log-zpatient_id = iv_patient_id.
      ls_field_log-field_name = ls_change-field_name.
      ls_field_log-changing_operation = iv_operation.
      ls_field_log-old_value = ls_change-old_value.
      ls_field_log-new_value = ls_change-new_value.
      ls_field_log-session_id = iv_session_id.
      ls_field_log-zchangeat = lv_timestamp.
      ls_field_log-zchangedby = sy-uname.

      APPEND ls_field_log TO rt_field_logs.

    ENDLOOP.

************************** End: For Log Mechanism | Pritam Chattopadhyay | 01-08-25 ********************************

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_patient_reg DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.

  PRIVATE SECTION.
    CONSTANTS: c_min         TYPE i VALUE 800000000,
               c_max         TYPE i VALUE 899999999,
               comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZHIMS_PAT_REG_OBS_REST'.
    DATA: id_max TYPE i.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_patient_reg RESULT result.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_patient_reg.

    METHODS setage FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_patient_reg~setage.
    METHODS customercreate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_patient_reg~customercreate.
    METHODS customerdelete FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_patient_reg~customerdelete.

    METHODS copyadress FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_patient_reg~copyadress.
    METHODS extendcustomerbtn FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_patient_reg~extendcustomerbtn.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_patient_reg RESULT result.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_patient_reg~mandatory_field_check.
    METHODS setagedob FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_patient_reg~setagedob.
    METHODS valid_fields FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_patient_reg~valid_fields.
    METHODS setgrnder FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_patient_reg~setgrnder.
    METHODS downloadfile FOR READ
      IMPORTING keys FOR FUNCTION zhims_i_patient_reg~downloadfile RESULT result.
    METHODS convert_date
      IMPORTING iv_date        TYPE zaadhar_no
      RETURNING VALUE(ev_date) TYPE zvdate.
    METHODS fileupload FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_patient_reg~fileupload.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_patient_reg RESULT result.
    METHODS uhid_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_patient_reg~uhid_check.
    METHODS print_striker FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_patient_reg~print_striker.
    METHODS pat_lab_api FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_patient_reg~pat_lab_api.
    METHODS patientprofile FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_patient_reg~patientprofile.
    METHODS setcountry FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_patient_reg~setcountry.
    METHODS updated_data_api FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_patient_reg~updated_data_api.
*    METHODS checkduplication FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_patient_reg~checkduplication.

**********************************************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.
    METHODS:

      __json2abap2
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.
**********************************************************************

ENDCLASS.

CLASS lhc_zhims_i_patient_reg IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.

    SELECT SINGLE FROM zpatient_reg FIELDS MAX( zpatient_id )  INTO @DATA(id_max).
    SELECT SINGLE FROM zpatient_reg_dt FIELDS MAX( zpatient_id )  INTO @DATA(id_max1).
    "Get max travel ID from draft table
*
    LOOP AT entities INTO DATA(entity).
      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.
*
      entity-zpatient_id = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_patient_reg.

    ENDLOOP.
  ENDMETHOD.

  METHOD setage.
    DATA: cr_tab        TYPE TABLE FOR CREATE zhims_i_patient_reg,    "input derived type
          mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_patient_reg, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_patient_reg,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_patient_reg.

    DATA : accdob   TYPE zhims_i_patient_reg-zaccu_dob,
           age      TYPE zhims_i_patient_reg-zage,
           age_unit TYPE zhims_i_patient_reg-zage_unit,
           dob      TYPE zhims_i_patient_reg-zdob,
           agedays  TYPE i.

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg FIELDS ( zdob zage zage_unit )
    WITH CORRESPONDING #( keys )
    RESULT DATA(patients)
    FAILED DATA(read_failed).
    DATA(curr_dt) = cl_abap_context_info=>get_system_date(  ).
    DATA lv_dob LIKE curr_dt.
    DATA lv_validfrom LIKE curr_dt.
    DATA lv_validto LIKE curr_dt.
*    DATA(lo_date) = new cl_bs_period_toolset_basics(  ).
    LOOP AT patients INTO DATA(lw_patient).
      lv_dob = lw_patient-zdob.
      lv_validfrom = lw_patient-zvalid_from.
      lv_validto = lw_patient-zvalid_to.
      accdob = lw_patient-zaccu_dob.
      age = lw_patient-zage.
      age_unit = lw_patient-zage_unit.


*   *************** Age Calculation ********************
      IF lv_dob IS NOT INITIAL.
        DATA(numofyear) = CONV i( curr_dt+0(4) ) - CONV i( lv_dob+0(4) ) .
        DATA(numofmonth) =  CONV i( curr_dt+4(2) ) - CONV i( lv_dob+4(2) ) .
        IF numofmonth < 0.
          numofmonth = numofmonth + 12.
        ENDIF.
        DATA(numofdays) = CONV i( curr_dt+6(2) ) - CONV i( lv_dob+6(2) ) .
        IF numofdays < 0.
          numofdays = 0.
        ENDIF.
*    data(newage) = |{ numofyear } 'Year' { numofmonth } 'Month' { numofdays } 'Day' | .
        DATA: newage     TYPE zhims_i_patient_reg-zage,
              newageunit TYPE zhims_i_patient_reg-zage_unit.
        IF numofyear IS NOT INITIAL.

          newage = numofyear.
          newageunit = 'Year(s)'.
        ELSE.
          IF numofmonth IS NOT INITIAL.
            newage = numofmonth.
            newageunit = 'Month(s)'.
          ELSEIF numofdays IS NOT INITIAL.
            newage = numofdays.
            newageunit = 'Day(s)'.
          ELSE.
            newageunit = 'Hour(s)'.
          ENDIF.
        ENDIF.

      ELSE.
        newage = age.

        newageunit = age_unit.
        dob = cl_abap_context_info=>get_system_date( ).
      ENDIF.
*   Calculation DOB and Ages
*********************************************************
      IF lv_validfrom IS INITIAL.
        lv_validfrom = cl_abap_context_info=>get_system_date( ).
        lv_validto = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                             )->value.

      ENDIF.



      MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
        ENTITY zhims_i_patient_reg

      UPDATE
      FIELDS ( zage zvalid_from zvalid_to zage_unit zpoststatus ) WITH
        VALUE #(   (
                      %tky = lw_patient-%tky
*                    %is_draft = patient-%is_draft
                      zvalid_from = lv_validfrom
                      zvalid_to   = lv_validto
*                    zdob        = ac_dob
                      zage        =  newage
                      zage_unit   =  newageunit
*                    zpoststatus = 'N'
                   %control = VALUE #(
                      zvalid_from    = if_abap_behv=>mk-on
                      zvalid_to      = if_abap_behv=>mk-on
*                    zdob           = if_abap_behv=>mk-on
                      zage           = if_abap_behv=>mk-on
                      zage_unit      = if_abap_behv=>mk-on
*                    zpoststatus    = if_abap_behv=>mk-on
                     ) ) )

        MAPPED mapped_resp
        FAILED failed_resp
        REPORTED  reported_resp.

    ENDLOOP.
  ENDMETHOD.

  METHOD setagedob.

*    DATA: cr_tab        TYPE TABLE FOR CREATE zhims_i_patient_reg,    "input derived type
*          mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_patient_reg, "response parameters
*          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_patient_reg,
*          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_patient_reg.
*
*    DATA : ac_age   TYPE zhims_i_patient_reg-zage,
*           ageunit  TYPE zhims_i_patient_reg-zage_unit,
*           ac_dob   TYPE zhims_i_patient_reg-zdob,
*           age_days TYPE i.
*
*
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg FIELDS ( zvalid_from zvalid_to )
    WITH CORRESPONDING #( keys )
    RESULT DATA(patient_valid)
    FAILED DATA(read_failed).
    LOOP AT patient_valid INTO DATA(valid).
      IF valid-zvalid_from IS INITIAL.
        valid-zvalid_from = cl_abap_context_info=>get_system_date( ).
        valid-zvalid_to = xco_cp=>sy->date( )->add( iv_day = 365
                                              )->as( xco_cp_time=>format->abap
                                            )->value.
      ELSE.
        valid-zvalid_to = valid-zvalid_from + 365.
      ENDIF.
      MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
             ENTITY zhims_i_patient_reg

           UPDATE
           FIELDS ( zage zvalid_from zvalid_to zage_unit zpoststatus ) WITH
             VALUE #(   (
                           %tky = valid-%tky

                           zvalid_from = valid-zvalid_from
                           zvalid_to   = valid-zvalid_to
                        %control = VALUE #(
                           zvalid_from    = if_abap_behv=>mk-on
                           zvalid_to      = if_abap_behv=>mk-on
                          ) ) )

             MAPPED DATA(mapped_resp)
             FAILED DATA(failed_resp)
             REPORTED DATA(reported_resp).
    ENDLOOP.
*
*    SELECT FROM zvh_age_unit FIELDS value_position, value_low, text INTO TABLE @DATA(it_vh).
*    SORT: it_vh BY value_position.
*
*    DATA(day) = to_upper( it_vh[ 1 ]-text ) .
*    DATA(hour) = to_upper( it_vh[ 2 ]-text ) .
*    DATA(month) = to_upper( it_vh[ 3 ]-text ) .
*    DATA(week) = to_upper( it_vh[ 4 ]-text ) .
*    DATA(year) = to_upper( it_vh[ 5 ]-text ).
*
*    IF ac_age IS NOT INITIAL AND ageunit IS NOT INITIAL.
*
*      IF ageunit = year.
*        age_days = ac_age * 365 .
*        ac_dob = xco_cp=>sy->date( )->subtract( iv_day = age_days
*                                                  )->as( xco_cp_time=>format->abap
*                                                  )->value.
*      ELSEIF ageunit = month.
*        age_days = ( ac_age * 30 ).
*        ac_dob = xco_cp=>sy->date( )->subtract( iv_day = age_days
*                                                 )->as( xco_cp_time=>format->abap
*                                                 )->value.
*      ELSEIF ageunit = day.
*        age_days = CONV i( ac_age ).
*        ac_dob = xco_cp=>sy->date( )->subtract( iv_day = age_days
*                                                 )->as( xco_cp_time=>format->abap
*                                                 )->value.
*      ELSEIF ageunit = hour.
*        ac_dob = cl_abap_context_info=>get_system_date( ).
*
*      ENDIF.
*    ENDIF.
*
*    MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
*      ENTITY zhims_i_patient_reg
*
*      UPDATE
*      FIELDS ( zdob ) WITH
*      VALUE #(  FOR patdob  IN patient_dob (
*                    %tky = patdob-%tky
*                    %is_draft = patdob-%is_draft
*                    zdob      = ac_dob
*                 %control = VALUE #(
*                    zdob           = if_abap_behv=>mk-on
*                   ) ) )
*
*      MAPPED mapped_resp
*      FAILED failed_resp
*      REPORTED  reported_resp.


  ENDMETHOD.


  METHOD customercreate.
    DATA: ls_bp      TYPE zpatient_reg_scom=>tys_a_business_partner_type,
          ls_address TYPE zpatient_reg_scom=>tys_a_business_partner_addre_2,
          lt_address TYPE TABLE OF zpatient_reg_scom=>tys_a_business_partner_addre_2,
          ls_role    TYPE zpatient_reg_scom=>tys_a_business_partner_role_ty,
          lt_role    TYPE TABLE OF zpatient_reg_scom=>tys_a_business_partner_role_ty.
*    DATA: obj_bp TYPE REF TO zcl_bp_create_handler.
    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
*    CREATE OBJECT obj_bp.
    DATA: obj_bp_api TYPE REF TO zcl_bp_api_handler.
    CREATE OBJECT obj_bp_api.
    TRY.
        DATA(v_guid) = cl_system_uuid=>if_system_uuid_static~create_uuid_c32( ).
      CATCH cx_uuid_error INTO DATA(r_uuid_exc).
    ENDTRY.

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(patients)
    FAILED DATA(failed_patients).

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    "   Business Partner Set
    ls_bp-business_partner_category = '1'.

    ls_bp-business_partner_grouping = 'ZPAT'.
    TRY.
        ls_bp-created_by_user = cl_abap_context_info=>get_user_business_partner_id(  ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    ls_bp-creation_date = sys_date.
    ls_bp-creation_time = systime_local.

    TRY.
        ls_bp-correspondence_language = cl_abap_context_info=>get_user_language_abap_format(  ).
      CATCH cx_abap_context_info_error INTO DATA(lx_langu).
        "handle exception
    ENDTRY.

    LOOP AT patients ASSIGNING FIELD-SYMBOL(<patient>) .
      SELECT SINGLE * FROM zpatient_reg WHERE zfname = @<patient>-zfname
                                              AND zmname = @<patient>-zmname
                                              AND zlname = @<patient>-zlname
                                              AND zmob = @<patient>-zmob
                                              INTO @DATA(ls_pat).

      SELECT SINGLE country FROM i_countryvh
      WHERE description =  @<patient>-zcountry INTO @DATA(lv_country).

      IF ls_pat IS INITIAL.


        ls_bp-first_name = <patient>-zfname.
        ls_bp-middle_name = <patient>-zmname.
        ls_bp-last_name = <patient>-zlname.
        IF <patient>-zgender = 'MALE' OR <patient>-zgender = 'BOY'.
          ls_bp-is_male = abap_true.
          ls_bp-is_female = abap_false.
          ls_bp-is_sex_unknown = abap_false.
        ELSEIF <patient>-zgender = 'OTHERS'.
          ls_bp-is_male = abap_false.
          ls_bp-is_female = abap_false.
        ELSE.
          ls_bp-is_male = abap_false.
          ls_bp-is_female = abap_true.
          ls_bp-is_sex_unknown = abap_false.
        ENDIF.
        "   Business Partner Address
        ls_address-city_name = <patient>-zcity.
*        ls_address-country = 'IN'.
        ls_address-country = lv_country.
        ls_address-county = <patient>-zlocality.
        ls_address-street_name = <patient>-zstr_adr.
        ls_address-pobox = <patient>-zps.
        ls_address-postal_code = <patient>-zpin_code.
        APPEND ls_address TO lt_address.
        DATA(lv_email) = <patient>-zemail.
        DATA(lv_mobile) = <patient>-zmob.

      ENDIF.
    ENDLOOP.
    IF ls_pat IS INITIAL.
      ls_role-business_partner_role = 'FLCU00'.
      APPEND ls_role TO lt_role.
      ls_role-business_partner_role = 'CRM000'.
      APPEND ls_role TO lt_role.
      IF <patient>-customerid IS INITIAL.
        TRY.
            ls_bp-business_partner_uuid = v_guid.
            DATA(ls_response) = obj_bp_api->customercreate( EXPORTING ls_bp_data = ls_bp lt_address_data = lt_address lt_role = lt_role lv_email = lv_email lv_mobile = lv_mobile ).
            IF ls_response IS NOT INITIAL.
              reported_patient-%msg = new_message_with_text(
                                                                  severity = if_abap_behv_message=>severity-information
*                                                 severity = if_abap_behv_message=>severity-success
                                                 text       = |Patient { ls_response-business_partner }, { ls_response-first_name } is created| ).
            ELSE.
              reported_patient-%msg = new_message_with_text(
                                                          severity = if_abap_behv_message=>severity-error
*                                                 severity = if_abap_behv_message=>severity-success
                                         text       = |Patient creation is failed| ).
            ENDIF.
            APPEND reported_patient  TO reported-zhims_i_patient_reg.
            CLEAR: reported_patient.

          CATCH cx_static_check INTO DATA(wa_obj).
            reported_patient-%msg = new_message_with_text(
                                                          severity = if_abap_behv_message=>severity-error
                                         text       = |Patient creation is failed| ).
            APPEND reported_patient  TO reported-zhims_i_patient_reg.
            CLEAR: reported_patient.
        ENDTRY.

        MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
        ENTITY zhims_i_patient_reg
          UPDATE
          FIELDS ( customerid ) WITH
            VALUE #(  FOR patient  IN patients (
                          %tky        = patient-%tky
                          customerid = ls_response-business_partner

                       %control = VALUE #(
*                      zpatient_id    = if_abap_behv=>mk-on
                           customerid  = if_abap_behv=>mk-on
                         ) ) )

            MAPPED DATA(mappedpat)
            FAILED DATA(failedpat)
            REPORTED  DATA(reportedpat).

        READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
        ENTITY zhims_i_patient_reg
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(patients_new)
        FAILED DATA(failedpatient).
        MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg UPDATE FROM VALUE #( FOR key IN keys (

                                                       zpatient_id = key-zpatient_id
                                                       zpoststatus = 'P'
                                                       %control-zpoststatus = if_abap_behv=>mk-on ) ).
        DATA: ls_patient LIKE LINE OF patients.
        LOOP AT patients_new INTO DATA(lw_patient).
          MOVE-CORRESPONDING lw_patient TO ls_patient.
        ENDLOOP.
        DATA: lo_http_client  TYPE REF TO if_web_http_client,
              lo_client_proxy TYPE REF TO /iwbep/if_cp_client_proxy,
              lo_request      TYPE REF TO /iwbep/if_cp_request_create,
              lo_response     TYPE REF TO /iwbep/if_cp_response_create.

        TRY.
            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                         comm_scenario  = comm_scenario
                                                         service_id = service_id
                                                        ).
            lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
            lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
              EXPORTING
                 is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                     proxy_model_id      = 'ZPATIENT_REG_SCOM'
                                                     proxy_model_version = '0001' )
                io_http_client             = lo_http_client
                iv_relative_service_root   = '' ).
*      CATCH cx_http_dest_provider_error.
*      CATCH /iwbep/cx_gateway cx_web_http_client_error.


            SELECT * FROM zbp_masterdata WHERE location = @ls_patient-zloc_detl AND role = 'CRM000' INTO TABLE @DATA(lt_salesarea).
*    " Sales Area Data create""""""""
            LOOP AT lt_salesarea INTO DATA(ls_salesarea).
              DATA:
                ls_salesarea_data TYPE zpatient_reg_scom=>tys_a_customer_sales_area_type.

              ASSERT lo_http_client IS BOUND.
              ls_salesarea_data = VALUE #(
                        customer                    = ls_patient-customerid
                        sales_organization          = ls_salesarea-salesorg
                        distribution_channel        = ls_salesarea-distchannel
                        division                    = ls_salesarea-division
                        currency                    = 'INR'
                        delivery_priority           = ls_salesarea-delivprior
                        item_order_probability_in   = ls_salesarea-orderprob
                        shipping_condition          = ls_salesarea-shipcondn
                        customer_payment_terms      = ls_salesarea-paymentterm
                        incoterms_classification    = ls_salesarea-incoterms
                        incoterms_location_1        = ls_salesarea-incotloc1
                        customer_account_assignmen  = ls_salesarea-accassgngrpcus
                         ).

              lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA' )->create_request_for_create( ).
              lo_request->set_business_data( ls_salesarea_data ).
              lo_response = lo_request->execute( ).



            ENDLOOP.

            reported_patient-%msg = new_message_with_text(
*                                   severity = if_abap_behv_message=>severity-information
                                       severity = if_abap_behv_message=>severity-success
                                       text       = |Sales data has been created for { ls_response-first_name }| ).
            APPEND reported_patient  TO reported-zhims_i_patient_reg.
            CLEAR: reported_patient.
          CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote_sale).
          CATCH /iwbep/cx_gateway INTO DATA(lx_gateway_sale).
          CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
          CATCH cx_http_dest_provider_error.
            RAISE SHORTDUMP lx_web_http_client_error.
            "handle exception
        ENDTRY.

*    " Company Code Data""""""""""""""""
        SELECT companycode, shortkey, paymentterm, reconacc  FROM zbp_masterdata WHERE location = @ls_patient-zloc_detl AND role = 'FLCU00' INTO TABLE @DATA(lt_companycode).
        LOOP AT lt_companycode INTO DATA(ls_companycode).
          DATA:
            ls_companycode_data TYPE zpatient_reg_scom=>tys_a_customer_company_type.
          TRY.
              ASSERT lo_http_client IS BOUND.
              ls_companycode_data = VALUE #(
                                  customer                    = ls_patient-customerid
                                  company_code                = ls_companycode-companycode
                                  layout_sorting_rule         = ls_companycode-shortkey
                                  payment_terms               = ls_companycode-paymentterm
                                  reconciliation_account      = ls_companycode-reconacc
                         ).

              lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_COMPANY' )->create_request_for_create( ).
              lo_request->set_business_data( ls_companycode_data ).
              lo_response = lo_request->execute( ).
*          lo_response-
              reported_patient-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-success
                                                       text       = |Company code data has been created for { ls_response-first_name }| ).
              APPEND reported_patient  TO reported-zhims_i_patient_reg.
              CLEAR: reported_patient.
            CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote_comp).
            CATCH /iwbep/cx_gateway INTO DATA(lx_gateway_comp).
*        CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
              RAISE SHORTDUMP lx_web_http_client_error.
          ENDTRY.
        ENDLOOP.
*    " Tax Data """"""""""""""""""'
        DATA : ls_tax_data TYPE zpatient_reg_scom=>tys_a_customer_sales_area_ta_2.
        TRY.
            ASSERT lo_http_client IS BOUND.
*        JOIG
            ls_tax_data = VALUE #(
                              customer                    = ls_patient-customerid
                              sales_organization          = ls_salesarea-salesorg
                              distribution_channel        = ls_salesarea-distchannel
                              division                    = ls_salesarea-division
                                  departure_country           = 'IN'
                              customer_tax_category       = 'JOIG'
                              customer_tax_classificatio  = ls_salesarea-joig
                       ).

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA_TAX' )->create_request_for_create( ).
            lo_request->set_business_data( ls_tax_data ).
            lo_response = lo_request->execute( ).
            CLEAR: ls_tax_data.
*            JOSG
            ls_tax_data = VALUE #(
                              customer                    = ls_patient-customerid
                              sales_organization          = ls_salesarea-salesorg
                              distribution_channel        = ls_salesarea-distchannel
                              division                    = ls_salesarea-division
                                   departure_country           = 'IN'
                              customer_tax_category       = 'JOSG'
                              customer_tax_classificatio  = ls_salesarea-josg
                       ).

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA_TAX' )->create_request_for_create( ).
            lo_request->set_business_data( ls_tax_data ).
            lo_response = lo_request->execute( ).

            CLEAR: ls_tax_data.
*            jocg
            ls_tax_data = VALUE #(
                              customer                    = ls_patient-customerid
                              sales_organization          = ls_salesarea-salesorg
                              distribution_channel        = ls_salesarea-distchannel
                              division                    = ls_salesarea-division
                              departure_country           = 'IN'
                              customer_tax_category       = 'JOCG'
                              customer_tax_classificatio  = ls_salesarea-jocg
                       ).

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA_TAX' )->create_request_for_create( ).
            lo_request->set_business_data( ls_tax_data ).
            lo_response = lo_request->execute( ).
            CLEAR: ls_tax_data.
*            joug
            ls_tax_data = VALUE #(
                       customer                    = ls_patient-customerid
                       sales_organization          = ls_salesarea-salesorg
                       distribution_channel        = ls_salesarea-distchannel
                       division                    = ls_salesarea-division
                       departure_country           = 'IN'
                       customer_tax_category       = 'JOUG'
                       customer_tax_classificatio  = ls_salesarea-joug
                ).

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA_TAX' )->create_request_for_create( ).
            lo_request->set_business_data( ls_tax_data ).
            lo_response = lo_request->execute( ).
            CLEAR: ls_tax_data.
*            JCOS
            ls_tax_data = VALUE #(
                              customer                    = ls_patient-customerid
                              sales_organization          = ls_salesarea-salesorg
                              distribution_channel        = ls_salesarea-distchannel
                              division                    = ls_salesarea-division
*                              departure_country           = 'DepartureCountry'
                              departure_country           = 'IN'
                              customer_tax_category       = 'JCOS'
                              customer_tax_classificatio  = ls_salesarea-jgos
                       ).

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA_TAX' )->create_request_for_create( ).
            lo_request->set_business_data( ls_tax_data ).
            lo_response = lo_request->execute( ).
            CLEAR: ls_tax_data.

*            JTC1
            ls_tax_data = VALUE #(
                              customer                    = ls_patient-customerid
                              sales_organization          = ls_salesarea-salesorg
                              distribution_channel        = ls_salesarea-distchannel
                              division                    = ls_salesarea-division
*                              departure_country           = 'DepartureCountry'
                              departure_country           = 'IN'
                              customer_tax_category       = 'JTC1'
                              customer_tax_classificatio  = ls_salesarea-jtc1
                       ).

            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_CUSTOMER_SALES_AREA_TAX' )->create_request_for_create( ).
            lo_request->set_business_data( ls_tax_data ).
            lo_response = lo_request->execute( ).
            CLEAR: ls_tax_data.

            reported_patient-%msg = new_message_with_text(
*                                                 severity = if_abap_behv_message=>severity-information
                                                     severity = if_abap_behv_message=>severity-success
                                                     text       = |Tax data has been created for { ls_response-first_name }| ).
            APPEND reported_patient  TO reported-zhims_i_patient_reg.
            CLEAR: reported_patient.
          CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote_tax).
          CATCH /iwbep/cx_gateway INTO DATA(lx_gateway_tax).
*        CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
            RAISE SHORTDUMP lx_web_http_client_error.
        ENDTRY.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD copyadress.
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_patient).

    MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
    UPDATE
    FIELDS (
    zcstr_adr zccity zcemail zclocality zcphone_no zcpin_code zcps zcpoofice
    zostr_adr zocity zoemail zolocality zophone_no zopin_code zops zopoofice
    ) WITH

    VALUE #( FOR ls_patient IN lt_patient (
* %tky = ls_patient-%tky
    %is_draft  = ls_patient-%is_draft
    zpatient_id = ls_patient-zpatient_id
    zccity = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zcity
    ELSE '' )
    zclocality = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zlocality
    ELSE '' )
    zcstr_adr = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zstr_adr
    ELSE '' )
    zcemail = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zemail
    ELSE '' )
    zcphone_no = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zmob
    ELSE '' )
    zcpin_code = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zpin_code
    ELSE '' )
    zcps = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zps
    ELSE '' )
    zcpoofice = COND #( WHEN ls_patient-ziscontaddr = 'X'
    THEN ls_patient-zpoofice
    ELSE '' )
    zocity = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zcity
    ELSE '' )
    zolocality = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zlocality
    ELSE '' )
    zostr_adr = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zstr_adr
    ELSE '' )
    zoemail = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zemail
    ELSE '' )
    zophone_no = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zmob
    ELSE '' )
    zopin_code = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zpin_code
    ELSE '' )
    zops = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zps
    ELSE '' )
    zopoofice = COND #( WHEN ls_patient-zisofcaddr = 'X'
    THEN ls_patient-zpoofice
    ELSE '' )
    %control = VALUE #(
    zccity = if_abap_behv=>mk-on
    zclocality = if_abap_behv=>mk-on
    zcstr_adr = if_abap_behv=>mk-on
    zcemail = if_abap_behv=>mk-on
    zcphone_no = if_abap_behv=>mk-on
    zcpin_code = if_abap_behv=>mk-on
    zcps = if_abap_behv=>mk-on
    zcpoofice = if_abap_behv=>mk-on
    zocity = if_abap_behv=>mk-on
    zolocality = if_abap_behv=>mk-on
    zostr_adr = if_abap_behv=>mk-on
    zoemail = if_abap_behv=>mk-on
    zophone_no = if_abap_behv=>mk-on
    zopin_code = if_abap_behv=>mk-on
    zops = if_abap_behv=>mk-on
    zopoofice = if_abap_behv=>mk-on
    ) ) )

    MAPPED DATA(mapped_data)
    FAILED DATA(failed_data)
    REPORTED DATA(reported_data).
  ENDMETHOD.

  METHOD extendcustomerbtn.
  ENDMETHOD.

  METHOD get_instance_features.

    SELECT FROM zvh_pat_type FIELDS value_position, value_low, text INTO TABLE @DATA(lt_pat_type).

    DATA(lv_dom) = lt_pat_type[ 1 ]-text.
    DATA(lv_inte) = lt_pat_type[ 2 ]-text.
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
    FIELDS ( zpattype zaadhar_no zpassport zfname customerid zcountry boolean )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_pattype).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PATREGIS'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    LOOP AT lt_pattype INTO DATA(ls_pattype).
      SELECT SINGLE * FROM zpatient_reg WHERE zpatient_id = @ls_pattype-zpatient_id AND customerid = @ls_pattype-customerid INTO @DATA(pat_db).
      APPEND VALUE #(
        %tky = ls_pattype-%tky

        %field-zaadhar_no = COND #( WHEN ls_pattype-zpattype = 'Domestic'
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
        %field-zpassport  = COND #( WHEN ls_pattype-zpattype = 'International'
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
        %field-zcountry = COND #( WHEN ls_pattype-zcountry = 'India'
                                       THEN if_abap_behv=>fc-f-read_only
                                       ELSE if_abap_behv=>fc-f-unrestricted )
         %field-zpoofice = COND #( WHEN ls_pattype-zcountry IS NOT INITIAL
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-unrestricted )

         %action-pat_lab_api = COND #( WHEN ls_pattype-boolean IS NOT INITIAL
                                       THEN if_abap_behv=>fc-o-disabled
                                       ELSE if_abap_behv=>fc-o-enabled )

        %action-edit      = COND #(    WHEN ( (   ls_pattype-customerid NE '1000107316' AND
                                                  pat_db IS NOT INITIAL AND
                                                  ls_auth-updateflag = abap_true )
                                             OR ( ls_pattype-customerid NE '1000107316'
                                                  AND pat_db IS INITIAL )     )

                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )


        %update           = COND #( WHEN ( (   ls_pattype-customerid NE '1000107316' AND
                                                  pat_db IS NOT INITIAL AND
                                                  ls_auth-updateflag = abap_true )
                                             OR ( ls_pattype-customerid NE '1000107316'
                                                  AND pat_db IS INITIAL )     )

                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )

        %delete          = COND #( WHEN ( (   ls_pattype-customerid NE '1000107316' AND
                                                  pat_db IS NOT INITIAL AND
                                                  ls_auth-deleteflag = abap_true )
                                             OR ( ls_pattype-customerid NE '1000107316'
                                                  AND pat_db IS INITIAL )     )

                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.

  ENDMETHOD.


  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_patient_reg.
    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_patient_reg
                FROM VALUE #( ( zpatient_id = entity-zpatient_id  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity zpatient_id = entity-zpatient_id  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_patient_reg.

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

          APPEND reported_patient  TO reported-zhims_i_patient_reg.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.




  METHOD customerdelete.

************************** Start: For Log Mechanism | Pritam Chattopadhyay | 01-08-25 ********************************
    " Types for field comparison
    TYPES: BEGIN OF ty_field_change,
             field_name TYPE string,
             old_value  TYPE string,
             new_value  TYPE string,
           END OF ty_field_change,
           tt_field_changes TYPE STANDARD TABLE OF ty_field_change WITH NON-UNIQUE DEFAULT KEY.

    DATA: lt_patient_data  TYPE STANDARD TABLE OF zpatient_reg,
          lt_complete_log  TYPE STANDARD TABLE OF zpatient_reg_log,
          lt_field_log     TYPE STANDARD TABLE OF zpat_field_log,
          ls_complete_log  TYPE zpatient_reg_log,
          lv_timestamp     TYPE tzntstmps,
          lv_log_id        TYPE string,
          lv_session_id    TYPE string,
          lt_field_changes TYPE tt_field_changes,
          lt_current_data  TYPE STANDARD TABLE OF zpatient_reg,
          lt_original_data TYPE STANDARD TABLE OF zpatient_reg.

    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_PATREG',
          lv_interval          TYPE c LENGTH 2  VALUE '01',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    DATA(lo_log_handler) = NEW zcl_patient_log_handler( ).        "*********** Class Object

    " Get current timestamp and session ID once for all operations
    GET TIME STAMP FIELD lv_timestamp.

    lo_log_handler->get_session_id(
      RECEIVING
        rv_session_id = lv_session_id
    ).

    "===========================================================================
    " HANDLE DELETE OPERATIONS - Complete record snapshot before deletion
    "===========================================================================

    " Read current data before deletion
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
      ENTITY zhims_i_patient_reg
      ALL FIELDS WITH CORRESPONDING #( keys )
*        ALL FIELDS WITH CORRESPONDING #( DELETE-ZHIMS_I_PATIENT_REG )
      RESULT DATA(lt_delete_data).

    LOOP AT lt_delete_data ASSIGNING FIELD-SYMBOL(<ls_delete>).

*      LO_LOG_HANDLER->GET_SESSION_ID(
*        RECEIVING
*          RV_SESSION_ID = DATA(LV_SESSION_ID)
*      ).

      lo_log_handler->create_complete_log_entry(
        EXPORTING
          iv_patient_id   = |{ <ls_delete>-zpatient_id }|
              iv_operation    = 'DELETE'
              iv_session_id   = lv_session_id
              ir_data         = REF #( <ls_delete> )
              iv_change_count = 0
*        RECEIVING
*          RS_LOG          =
      ).

      TRY.
          " Get unique log ID for this operation
          lo_log_handler->get_next_log_id(
            RECEIVING
              rv_log_id = lv_log_id           "CATCH CX_NUMBER_RANGES.
          ).
*

          " Create complete log entry for DELETE (snapshot of deleted record)
          lo_log_handler->create_complete_log_entry(
            EXPORTING
              iv_patient_id   = |{ <ls_delete>-zpatient_id }|
              iv_operation    = 'DELETE'
              iv_session_id   = lv_session_id
              ir_data         = REF #( <ls_delete> )
              iv_change_count = 0
            RECEIVING
              rs_log          = ls_complete_log
          ).


          ls_complete_log-logid = lv_log_id.
          ls_complete_log-zchangeat = lv_timestamp.
          ls_complete_log-zchangedby = sy-uname.

          APPEND ls_complete_log TO lt_complete_log.

          " For DELETE, log all populated fields as "deleted" values
          CLEAR: lt_field_changes.
          IF <ls_delete>-zpatient_id IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPATIENT_ID' old_value = |{ <ls_delete>-zpatient_id }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-externalcustomer IS NOT INITIAL.
            APPEND VALUE #( field_name = 'EXTERNALCUSTOMER' old_value = |{ <ls_delete>-externalcustomer }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-customerid IS NOT INITIAL.
            APPEND VALUE #( field_name = 'CUSTOMERID' old_value = |{ <ls_delete>-customerid }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zloc_detl IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZLOC_DETL' old_value = |{ <ls_delete>-zloc_detl }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zvalid_from IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZVALID_FROM' old_value = |{ <ls_delete>-zvalid_from }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zvalid_to IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZVALID_TO' old_value = |{ <ls_delete>-zvalid_to }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-ztitle IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZTITLE' old_value = |{ <ls_delete>-ztitle }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zfname IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZFNAME' old_value = |{ <ls_delete>-zfname }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zmname IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZMNAME' old_value = |{ <ls_delete>-zmname }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zlname IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZLNAME' old_value = |{ <ls_delete>-zlname }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-concatenated_name IS NOT INITIAL.
            APPEND VALUE #( field_name = 'CONCATENATED_NAME' old_value = |{ <ls_delete>-concatenated_name }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-concatenated_add IS NOT INITIAL.
            APPEND VALUE #( field_name = 'CONCATENATED_ADD' old_value = |{ <ls_delete>-concatenated_add }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zmarital_status IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZMARITAL_STATUS' old_value = |{ <ls_delete>-zmarital_status }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zreligion IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZRELIGION' old_value = |{ <ls_delete>-zreligion }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zdob IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZDOB' old_value = |{ <ls_delete>-zdob }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zaccu_dob IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZACCU_DOB' old_value = |{ <ls_delete>-zaccu_dob }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zage IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZAGE' old_value = |{ <ls_delete>-zage }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zage_unit IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZAGE_UNIT' old_value = |{ <ls_delete>-zage_unit }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zethnicity IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZETHNICITY' old_value = |{ <ls_delete>-zethnicity }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zblood_grp IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZBLOOD_GRP' old_value = |{ <ls_delete>-zblood_grp }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zgender IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZGENDER' old_value = |{ <ls_delete>-zgender }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zpattype IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPATTYPE' old_value = |{ <ls_delete>-zpattype }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcountry IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCOUNTRY' old_value = |{ <ls_delete>-zcountry }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zaadhar_no IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZAADHAR_NO' old_value = |{ <ls_delete>-zaadhar_no }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zpassport IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPASSPORT' old_value = |{ <ls_delete>-zpassport }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcard_assgn IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCARD_ASSGN' old_value = |{ <ls_delete>-zcard_assgn }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zreg_typ IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZREG_TYP' old_value = |{ <ls_delete>-zreg_typ }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zstr_adr IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZSTR_ADR' old_value = |{ <ls_delete>-zstr_adr }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zlocality IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZLOCALITY' old_value = |{ <ls_delete>-zlocality }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcity IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCITY' old_value = |{ <ls_delete>-zcity }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zpin_code IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPIN_CODE' old_value = |{ <ls_delete>-zpin_code }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-district IS NOT INITIAL.
            APPEND VALUE #( field_name = 'DISTRICT' old_value = |{ <ls_delete>-district }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-provience IS NOT INITIAL.
            APPEND VALUE #( field_name = 'PROVIENCE' old_value = |{ <ls_delete>-provience }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zps IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPS' old_value = |{ <ls_delete>-zps }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zpoofice IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPOOFICE' old_value = |{ <ls_delete>-zpoofice }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zmob IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZMOB' old_value = |{ <ls_delete>-zmob }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zmob2 IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZMOB2' old_value = |{ <ls_delete>-zmob2 }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zemail IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZEMAIL' old_value = |{ <ls_delete>-zemail }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-ziscontaddr IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZISCONTADDR' old_value = |{ <ls_delete>-ziscontaddr }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcstr_adr IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCSTR_ADR' old_value = |{ <ls_delete>-zcstr_adr }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zclocality IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCLOCALITY' old_value = |{ <ls_delete>-zclocality }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zccity IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCCITY' old_value = |{ <ls_delete>-zccity }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcpin_code IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCPIN_CODE' old_value = |{ <ls_delete>-zcpin_code }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcps IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCPS' old_value = |{ <ls_delete>-zcps }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcpoofice IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCPOOFICE' old_value = |{ <ls_delete>-zcpoofice }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcphone_no IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCPHONE_NO' old_value = |{ <ls_delete>-zcphone_no }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcemail IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCEMAIL' old_value = |{ <ls_delete>-zcemail }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zisofcaddr IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZISOFCADDR' old_value = |{ <ls_delete>-zisofcaddr }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zostr_adr IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOSTR_ADR' old_value = |{ <ls_delete>-zostr_adr }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zolocality IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOLOCALITY' old_value = |{ <ls_delete>-zolocality }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zocity IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOCITY' old_value = |{ <ls_delete>-zocity }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zopin_code IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOPIN_CODE' old_value = |{ <ls_delete>-zopin_code }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zops IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOPS' old_value = |{ <ls_delete>-zops }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zopoofice IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOPOOFICE' old_value = |{ <ls_delete>-zopoofice }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zophone_no IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOPHONE_NO' old_value = |{ <ls_delete>-zophone_no }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zoemail IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZOEMAIL' old_value = |{ <ls_delete>-zoemail }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zernam IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZERNAM' old_value = |{ <ls_delete>-zernam }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zerdat IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZERDAT' old_value = |{ <ls_delete>-zerdat }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-ztime IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZTIME' old_value = |{ <ls_delete>-ztime }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zpoststatus IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZPOSTSTATUS' old_value = |{ <ls_delete>-zpoststatus }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-boolean IS NOT INITIAL.
            APPEND VALUE #( field_name = 'BOOLEAN' old_value = |{ <ls_delete>-boolean }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-attachment IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ATTACHMENT' old_value = |{ <ls_delete>-attachment }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-mimetype IS NOT INITIAL.
            APPEND VALUE #( field_name = 'MIMETYPE' old_value = |{ <ls_delete>-mimetype }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-filename IS NOT INITIAL.
            APPEND VALUE #( field_name = 'FILENAME' old_value = |{ <ls_delete>-filename }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-ppattachment IS NOT INITIAL.
            APPEND VALUE #( field_name = 'PPATTACHMENT' old_value = |{ <ls_delete>-ppattachment }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-ppmimetype IS NOT INITIAL.
            APPEND VALUE #( field_name = 'PPMIMETYPE' old_value = |{ <ls_delete>-ppmimetype }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-ppfilename IS NOT INITIAL.
            APPEND VALUE #( field_name = 'PPFILENAME' old_value = |{ <ls_delete>-ppfilename }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcreatedby IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCREATEDBY' old_value = |{ <ls_delete>-zcreatedby }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zcreatedat IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCREATEDAT' old_value = |{ <ls_delete>-zcreatedat }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zchngdby IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZCHNGDBY' old_value = |{ <ls_delete>-zchngdby }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zlcllastchanged IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZLCLLASTCHANGED' old_value = |{ <ls_delete>-zlcllastchanged }| new_value = '' ) TO lt_field_changes.
          ENDIF.
          IF <ls_delete>-zlastchanged IS NOT INITIAL.
            APPEND VALUE #( field_name = 'ZLASTCHANGED' old_value = |{ <ls_delete>-zlastchanged }| new_value = '' ) TO lt_field_changes.
          ENDIF.



*            CLEAR: LT_FIELD_CHANGES.
*            IF <LS_DELETE>-ZFNAME IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZFNAME' OLD_VALUE = |{ <LS_DELETE>-ZFNAME }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZLNAME IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZLNAME' OLD_VALUE = |{ <LS_DELETE>-ZLNAME }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZMOB IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZMOB' OLD_VALUE = |{ <LS_DELETE>-ZMOB }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZEMAIL IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZEMAIL' OLD_VALUE = |{ <LS_DELETE>-ZEMAIL }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZSTR_ADR IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZSTR_ADR' OLD_VALUE = |{ <LS_DELETE>-ZSTR_ADR }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZCITY IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZCITY' OLD_VALUE = |{ <LS_DELETE>-ZCITY }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZPIN_CODE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZPIN_CODE' OLD_VALUE = |{ <LS_DELETE>-ZPIN_CODE }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZAGE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZAGE' OLD_VALUE = |{ <LS_DELETE>-ZAGE }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZGENDER IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZGENDER' OLD_VALUE = |{ <LS_DELETE>-ZGENDER }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            IF <LS_DELETE>-ZPATTYPE IS NOT INITIAL.
*              APPEND VALUE #( FIELD_NAME = 'ZPATTYPE' OLD_VALUE = |{ <LS_DELETE>-ZPATTYPE }| NEW_VALUE = '' ) TO LT_FIELD_CHANGES.
*            ENDIF.
*            " Add more fields as needed...

          " Create field-level log entries
          lo_log_handler->create_field_log_entries(
            EXPORTING
              iv_patient_id    = |{ <ls_delete>-zpatient_id }|
              iv_operation     = 'DELETE'
              iv_session_id    = lv_session_id
              iv_log_id        = lv_log_id
              it_field_changes = lt_field_changes
            RECEIVING
              rt_field_logs    = lt_field_log
          ).

*          LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
*            IV_PATIENT_ID     = |{ <LS_DELETE>-ZPATIENT_ID }|
*            IV_OPERATION      = 'DELETE'
*            IV_SESSION_ID     = LV_SESSION_ID
*            IV_LOG_ID         = LV_LOG_ID
*            IT_FIELD_CHANGES  = LT_FIELD_CHANGES
*          ).
*          APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
**            APPEND LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

        CATCH cx_number_ranges INTO DATA(lx_error).
*            MESSAGE e001(zpatient) WITH 'Error getting log ID:' lx_error->get_text( ).

      ENDTRY.

    ENDLOOP.

  ENDMETHOD.

  METHOD valid_fields.
    " Get current field values
    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
    DATA failed_pat LIKE LINE OF failed-zhims_i_patient_reg.
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).
      CLEAR reported_patient.
      DATA(error_label) = CONV string( '' ).
      DATA error_name TYPE sxco_ad_object_name.
*      DATA(pinlength) = strlen( entity-zpin_code ).
      DATA(moblength) = strlen( entity-zmob ).
      DATA(aadharlength) = strlen( entity-zaadhar_no ).
      reported_patient-%tky = entity-%tky.
      " Pin Code
*      IF entity-zpin_code IS NOT INITIAL AND pinlength <> 6.
*        reported_patient-%element-zpin_code = if_abap_behv=>mk-on.
*        error_name =  entity-zpin_code.
*
*        TRY.
*            error_label = xco_cp_abap_repository=>object->dtel->for( |ZPIN_CODE| )->content( )->get_heading_field_label(  )-text.
*          CATCH cx_root.
*            error_label = error_name.
*        ENDTRY.
*        reported_patient-%msg = new_message_with_text(
*                                                     severity = if_abap_behv_message=>severity-error
*                                                     text       = |Mandatory field { error_label } is { pinlength } digits, it should be 6| ).
*        APPEND reported_patient  TO reported-zhims_i_patient_reg.
*        CLEAR reported_patient.
*        failed_pat-%key = entity-%key.
*        APPEND failed_pat  TO failed-zhims_i_patient_reg.
*        CLEAR failed_pat.
*
*      ENDIF.
      "    Mobile
      IF entity-zmob IS NOT INITIAL AND moblength <> 10.
        reported_patient-%element-zmob = if_abap_behv=>mk-on.
        error_name =  entity-zmob .

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |ZMOB| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |Mandatory field { error_label } is { moblength } digits, it should be 10| ).
        APPEND reported_patient  TO reported-zhims_i_patient_reg.
        CLEAR reported_patient.
        failed_pat-%key = entity-%key.
        APPEND failed_pat  TO failed-zhims_i_patient_reg.
        CLEAR failed_pat.
      ENDIF.

      "    AADHAR
      IF entity-zaadhar_no IS NOT INITIAL AND aadharlength <> 12.
        reported_patient-%element-zaadhar_no = if_abap_behv=>mk-on.
        error_name =  entity-zaadhar_no .
        failed_pat-%key = entity-%key.
        APPEND failed_pat  TO failed-zhims_i_patient_reg.
        CLEAR failed_pat.

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |ZAADHAR_NO| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |Mandatory field { error_label } is { aadharlength } digits, it should be 12| ).
        APPEND reported_patient  TO reported-zhims_i_patient_reg.
        CLEAR reported_patient.
        failed_pat-%key = entity-%key.
        APPEND failed_pat  TO failed-zhims_i_patient_reg.
        CLEAR failed_pat.
      ENDIF.

      "Location Validation add on 09-10-2025
      IF entity-zloc_detl IS NOT INITIAL.
        DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).
        SELECT SINGLE * FROM zc_userlocation WHERE user_cb = @lv_user INTO @DATA(lv_loc).
        IF entity-zloc_detl <>  lv_loc-location.
          IF lv_loc-location IS INITIAL AND ( entity-zloc_detl = 'KOLKATA' OR entity-zloc_detl = 'SILIGURI' ).

          ELSE.
            reported_patient-%element-zloc_detl = if_abap_behv=>mk-on.
            error_name = entity-zloc_detl.
            failed_pat-%key = entity-%key.
            APPEND failed_pat TO failed-zhims_i_patient_reg.
            CLEAR failed_pat.
            TRY.
                error_label = xco_cp_abap_repository=>object->dtel->for( |ZLOC_DETL| )->content( )->get_heading_field_label(  )-text.
              CATCH cx_root.
                error_label = error_name.
            ENDTRY.

            reported_patient-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = |Patient Location Mismatch with Your Location| ).
            APPEND reported_patient  TO reported-zhims_i_patient_reg.
            CLEAR reported_patient.
            failed_pat-%key = entity-%key.
            APPEND failed_pat  TO failed-zhims_i_patient_reg.
            CLEAR failed_pat.
          ENDIF.
        ENDIF.

      ENDIF.
*      APPEND reported_patient  TO reported-zhims_i_patient_reg.

    ENDLOOP.
  ENDMETHOD.

  METHOD setgrnder.
    DATA lv_gender TYPE zhims_i_patient_reg-zgender.
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
  ENTITY zhims_i_patient_reg
  FIELDS ( ztitle zgender )
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_pattype).
*  IF lt_pattype[ 1 ]-customerid is INITIAL.
    SELECT FROM zvh_title FIELDS value_position, value_low, text INTO TABLE @DATA(lt_pat_title).
    SORT: lt_pat_title BY value_position.
    DATA(lv_mrs) = lt_pat_title[ 2 ]-value_low.
    DATA(lv_ms) = lt_pat_title[ 5 ]-value_low.
    DATA(lv_mr) = lt_pat_title[ 4 ]-value_low.
    DATA(lv_mast) = lt_pat_title[ 3 ]-value_low.
    DATA(lv_miss) = lt_pat_title[ 13 ]-value_low.
    LOOP AT lt_pattype INTO DATA(ls_patient).
      DATA(lv_title) = ls_patient-ztitle.
      lv_title = to_upper( lv_title ).
      IF lv_title = lv_ms OR lv_title = lv_mrs OR lv_title =  lv_miss.

        lv_gender = 'FEMALE'.

      ELSEIF lv_title = lv_mr OR lv_title = lv_mast.
        lv_gender = 'MALE'.

      ELSE.
        lv_gender = ''.
      ENDIF.



      MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
      ENTITY zhims_i_patient_reg
    UPDATE
    FIELDS ( zgender ) WITH
      VALUE #( (
                    %tky = ls_patient-%tky
                      zgender = lv_gender

                 %control = VALUE #(
                    zgender    = if_abap_behv=>mk-on )
                    ) ) .
    ENDLOOP.
*    endif.
  ENDMETHOD.

  METHOD downloadfile.
  ENDMETHOD.

  METHOD fileupload.
    TYPES: BEGIN OF ty_patient,
             zpatient_id      TYPE c LENGTH 10,
             externalcustomer TYPE c LENGTH 10,
             customerid       TYPE c LENGTH 10,
             zloc_detl        TYPE zloc_detl,
             zvalid_from      TYPE c LENGTH 12,
             zvalid_to        TYPE c LENGTH 12,
             ztitle           TYPE ztitle,
             zfname           TYPE zfname,
             zmname           TYPE zmname,
             zlname           TYPE zlname,
*             concatenated_name TYPE c LENGTH 120,
*             concatenated_add  TYPE c LENGTH 200,
             zmarital_status  TYPE zmarital_status,
             zreligion        TYPE zreligion,
             zdob             TYPE  c LENGTH 12,
             zaccu_dob        TYPE abap_boolean,
             zage             TYPE zage,
             zage_unit        TYPE zage_unit,
             zethnicity       TYPE zethnicity,
             zblood_grp       TYPE zblood_group,
             zgender          TYPE zgender,
             zpattype         TYPE c LENGTH 20,
             zaadhar_no       TYPE zaadhar_no,
             zpassport        TYPE zpassport,
             zcard_assgn      TYPE zcard_assgn,
             zreg_typ         TYPE zreg_type,
             zstr_adr         TYPE zstreet_addr,
             zlocality        TYPE zlocality,
             zcity            TYPE zcity,
             zpin_code        TYPE ad_pstcd1,
             zps              TYPE zps,
             zpoofice         TYPE zpooffice,
             zmob             TYPE zphone_no,
             zemail           TYPE zemail,
             zcstr_adr        TYPE zstreet_addr,
             zclocality       TYPE zlocality,
             zccity           TYPE zcity,
             zcpin_code       TYPE zpin_code,
             zcps             TYPE zps,
             zcphone_no       TYPE zphone_no,
             zcemail          TYPE zemail,
             zostr_adr        TYPE zstreet_addr,
             zolocality       TYPE zlocality,
             zocity           TYPE zcity,
             zopin_code       TYPE zpin_code,
             zops             TYPE zps,
             zophone_no       TYPE zphone_no,
             zoemail          TYPE zemail,
           END OF ty_patient.
    DATA: lt_excel_pat TYPE TABLE OF ty_patient.
    DATA lt_patient_reg TYPE TABLE FOR CREATE zhims_i_patient_reg.
    DATA ls_patient_reg LIKE LINE OF lt_patient_reg.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
      lo_worksheet->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_excel_pat ) )->if_xco_xlsx_ra_operation~execute( ).
      DELETE ADJACENT DUPLICATES FROM lt_excel_pat.
      DELETE lt_excel_pat WHERE zpatient_id IS INITIAL.
      LOOP AT lt_excel_pat ASSIGNING FIELD-SYMBOL(<fs_patient>).
        ls_patient_reg-%cid = <fs_patient>-zpatient_id && <fs_patient>-customerid.

        MOVE-CORRESPONDING <fs_patient> TO ls_patient_reg.
        DATA(fromdate) = convert_date( <fs_patient>-zvalid_from ).
        DATA(todate) = convert_date( <fs_patient>-zvalid_to ).
        DATA(dob) = convert_date( <fs_patient>-zdob ).
        ls_patient_reg-zvalid_from = fromdate.
        ls_patient_reg-zvalid_to = todate.
        ls_patient_reg-zdob = dob.
        ls_patient_reg-zgender =  to_upper( <fs_patient>-zgender ).
        APPEND ls_patient_reg TO lt_patient_reg.
        CLEAR: ls_patient_reg, fromdate, todate, dob.
      ENDLOOP.
*      DELETE ADJACENT DUPLICATES FROM lt_patient_reg COMPARING customerid.
      MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
        ENTITY zhims_i_patient_reg
        CREATE FIELDS (
         externalcustomer  customerid         zloc_detl          zvalid_from
         zvalid_to         ztitle            zfname            zmname            zlname
        concatenated_name concatenated_add  zmarital_status   zreligion         zdob
        zage            zage_unit       zethnicity      zblood_grp      zgender
        zpattype        zaadhar_no      zpassport       zcard_assgn     zreg_typ
        zstr_adr        zlocality       zcity           zpin_code       zps    zpoofice
        zmob            zemail          ziscontaddr     zcstr_adr       zclocality
        zccity          zcpin_code      zcps            zcphone_no      zcemail
        zisofcaddr
        zostr_adr       zolocality      zocity          zopin_code      zops
        zophone_no      zoemail
       ) WITH lt_patient_reg
      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).

    ENDIF.
  ENDMETHOD.
  METHOD convert_date.
    IF strlen( iv_date ) = 10.
      DATA: new_date TYPE c LENGTH 8,
            day(2),
            month(2),
            year(4).

      day(2) = iv_date(2).
      month(2) = iv_date+3(2).
      year(4) = iv_date+6(4).
      new_date = |{ year }| &&  |{ month }| && |{ day }|.
      ev_date = CONV #( new_date ).
    ELSE.
      DATA(lv_message) =  |Formatting error in Excel Date(DD.MM.YYYY).|.
    ENDIF.
  ENDMETHOD.
  METHOD get_global_authorizations.
*    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
*        ENTITY zhims_i_patient_reg
*        FIELDS ( zpattype zaadhar_no zpassport zfname customerid )
*        WITH CORRESPONDING #( keys )
*        RESULT DATA(lt_pattype).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PATREGIS'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%create =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
*    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
*      IF ls_auth-updateflag = abap_true.
*        result-%update =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%update =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
*    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*      IF ls_auth-deleteflag = abap_true.
*        result-%delete =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."


  ENDMETHOD.

*  METHOD checkduplication.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
*    DATA failed_patient LIKE LINE OF failed-zhims_i_patient_reg.
*
*    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
*    ENTITY zhims_i_patient_reg
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*      SELECT SINGLE * FROM zpatient_reg WHERE zmob = @entity-zmob
*                                          INTO @DATA(ls_pat).
*      IF ls_pat IS NOT INITIAL.
*
*        failed_patient-%key = entity-%key.
*
*        reported_patient-%msg = new_message_with_text(
*                                                     severity = if_abap_behv_message=>severity-error
*                                                     text       = |Patient is Already Registerd. UHID { ls_pat-customerid }| ).
*        APPEND reported_patient  TO reported-zhims_i_patient_reg.
*        APPEND failed_patient TO failed-zhims_i_patient_reg.
*        CLEAR: failed_patient.
*
*      ENDIF.
*    ENDLOOP.
*
*  ENDMETHOD.

  METHOD uhid_check.
    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
    DATA failed_patient LIKE LINE OF failed-zhims_i_patient_reg.

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      IF entity-customerid  IS INITIAL.

        failed_patient-%key = entity-%key.

        reported_patient-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |Internal Error Occured. Please Try Again.| ).
        APPEND reported_patient  TO reported-zhims_i_patient_reg.
        APPEND failed_patient TO failed-zhims_i_patient_reg.
        CLEAR: failed_patient.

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
             pat_full_name TYPE string, "zipd_adm-full_name,         "1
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

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
      ENTITY zhims_i_patient_reg  ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(lt_reg_pdf)           "Admission
       FAILED DATA(lt_reg_pdf_failed).

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).

    LOOP AT lt_reg_pdf ASSIGNING FIELD-SYMBOL(<fs_reg_pdf>).

      SELECT SINGLE ztitle, zfname, zmname, zlname, zpatient_id, customerid, zgender, zdob, zage, zage_unit, zcreatedat FROM zpatient_reg
      WHERE customerid EQ @<fs_reg_pdf>-customerid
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

      DATA lv_createdat TYPE c LENGTH 25.
      lv_createdat = ls_pat_reg-zcreatedat.
      SHIFT lv_createdat LEFT DELETING LEADING space.
      wa_xml-pname_txt      = 'P/Name:'.
      wa_xml-pat_full_name  = lv_full_name.
      wa_xml-uhid_txt       = 'UHID:'.
      wa_xml-uhid           = ls_pat_reg-customerid.
      wa_xml-date_txt       = 'D/O/R'.                       "Date Of Registration
*      WA_XML-DATE           = LS_PAT_REG-ZCREATEDAT( 8 ).    "20250410061454.8975300
      wa_xml-date = substring( val = lv_createdat off = 0 len = 8 ).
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

    <fs_reg_pdf>-attachment = lv_pdf.
    <fs_reg_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE 'Striker_'  <fs_reg_pdf>-zpatient_id '.PDF' INTO <fs_reg_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg
    UPDATE FIELDS ( attachment mimetype filename )
    WITH CORRESPONDING #( lt_reg_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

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

  METHOD pat_lab_api.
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
          lv_url      TYPE string.      "07-04-2026
    DATA: ls_api_log TYPE zpat_api_log. "07-04-2026
    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
    DATA failed_pat LIKE LINE OF failed-zhims_i_patient_reg.
    CLEAR reported_patient.
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
      ENTITY zhims_i_patient_reg ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_final_lab).

    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_path_lab>).


      CONCATENATE <fs_path_lab>-zstr_adr <fs_path_lab>-zlocality <fs_path_lab>-zps
       <fs_path_lab>-zcity <fs_path_lab>-zpin_code INTO wa_path_lab-address SEPARATED BY space.

      IF <fs_path_lab>-zgender = 'MALE'.
        wa_path_lab-gender = 'M'.
      ELSEIF <fs_path_lab>-zgender = 'FEMALE'.
        wa_path_lab-gender = 'F'.
      ENDIF.

      SHIFT <fs_path_lab>-zage  LEFT DELETING LEADING '0'.

      wa_path_lab-pcode             = <fs_path_lab>-customerid.
      wa_path_lab-title             = <fs_path_lab>-ztitle.
      wa_path_lab-fname             = <fs_path_lab>-zfname.
      wa_path_lab-mname             = <fs_path_lab>-zmname.
      wa_path_lab-lname             = <fs_path_lab>-zlname.
      wa_path_lab-dateofbirth       = <fs_path_lab>-zdob.
      wa_path_lab-age               = <fs_path_lab>-zage.
      wa_path_lab-age_unit          = <fs_path_lab>-zage_unit.
      wa_path_lab-mobile_no         = <fs_path_lab>-zmob.
      wa_path_lab-emailid           = <fs_path_lab>-zemail.
      wa_path_lab-ipdopdno          = 'EMERGENCY'.
      IF to_upper( <fs_path_lab>-zloc_detl ) = 'KOLKATA'.
        wa_path_lab-plant             = 'KL01'.
      ELSEIF to_upper( <fs_path_lab>-zloc_detl ) = 'SILIGURI'.
        wa_path_lab-plant             = 'SL01'.
      ENDIF.
    ENDLOOP.
    ls_api_log-patientid         = <fs_path_lab>-zpatient_id. "10-04-2026
    ls_api_log-customerid      = <fs_path_lab>-customerid. "10-04-2026

    wa_final-limsauthkey = 'HMSAh!Q1s74e'.
    MOVE-CORRESPONDING wa_path_lab TO wa_final-data.

    DATA lr_data_rcpt TYPE REF TO data.
    DATA: iv_xstring  TYPE xstring .
    DATA(ld_json) = /ui2/cl_json=>serialize( data = wa_final ).
    ld_json = /ui2/cl_json=>serialize( data          = wa_final
                   format_output = abap_true ).
    "******************************************10-04-2026************************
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
    "******************************************************************************10-04-2026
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
        lo_web_http_client->get_http_request( )->set_text( i_text = ld_json ).

        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
        DATA(lv_status) = http_response->get_status( )."10-04-2026
        DATA(response)  =  lo_web_http_client->get_http_request( )->get_text( ).

        " ----------------"10-04-2026 NEW: Capture Status and Response Text -------------------------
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
        "******************************************END : 10-04-2026************************
        IF response IS NOT INITIAL.

          MODIFY ENTITY IN LOCAL MODE zhims_i_patient_reg
          UPDATE FIELDS ( boolean )
          WITH VALUE #( FOR ls_reg IN it_final_lab (
                          %key = ls_reg-%key
                          %is_draft = ls_reg-%is_draft
                          boolean = 'X'
                      %control = VALUE #(
                     boolean     = if_abap_behv=>mk-on
                    ) ) )
                     FAILED DATA(api_failed)
                    REPORTED DATA(api_reported) .

        ENDIF.
        "******************************************10-04-2026************************
        IF ls_api_log IS NOT INITIAL.
          MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
           ENTITY zhims_i_patient_reg
             CREATE BY \_log
               AUTO FILL CID
               " Added fields: StatusCode, ResponseText
               FIELDS ( patientid customerid  zdate ztime url json
               flag systemdate systemtime  statuscode triggered responsetext zcreatedby )
               WITH VALUE #(
                FOR ls_c IN it_final_lab WHERE ( zpatient_id = <fs_path_lab>-zpatient_id )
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
                         triggered    = 'E-MED CARD'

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
        "******************************************10-04-2026************************
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
        "******************************************10-04-2026************************
        APPEND VALUE #(
               %tky = <fs_path_lab>-%tky
               %msg = new_message_with_text(
                        severity = if_abap_behv_message=>severity-error
                        text     = 'API Connection Error.'
                      )
             ) TO reported-zhims_i_patient_reg.
        "******************************************10-04-2026************************
    ENDTRY.


  ENDMETHOD.



  METHOD patientprofile.

**********************************************************************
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

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
**********************************************************************
    TYPES: BEGIN OF ty_profile,
             date       TYPE datum,
             service    TYPE c LENGTH 20,
             consultant TYPE c LENGTH 120,
             diagnosis  TYPE c LENGTH 6000,
             medication TYPE c LENGTH 6000,
             procedure  TYPE c LENGTH 6000,
             signature  TYPE zattach,
           END OF ty_profile.

    TYPES: BEGIN OF ty_allergies,
             allergies TYPE c LENGTH 1000,
           END OF ty_allergies.

    TYPES: BEGIN OF ty_footer,
             communica_diseases TYPE c LENGTH 1000,
           END OF ty_footer.

    TYPES: BEGIN OF ty_final,
             patientname TYPE c LENGTH 150,
             uhid        TYPE c LENGTH 10,
             age         TYPE c LENGTH 40,
             sex         TYPE zgender,
             allergies   TYPE STANDARD TABLE OF ty_allergies WITH NON-UNIQUE DEFAULT KEY,
             dtl         TYPE STANDARD TABLE OF ty_profile WITH NON-UNIQUE DEFAULT KEY,
             footer      TYPE STANDARD TABLE OF ty_footer WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_final.

    DATA: it_dtl       TYPE STANDARD TABLE OF ty_profile,
          wa_dtl       TYPE ty_profile,
          it_allergies TYPE STANDARD TABLE OF ty_allergies,
          wa_allergies TYPE ty_allergies,
          it_footer    TYPE STANDARD TABLE OF ty_footer,
          wa_footer    TYPE ty_footer.

    DATA: wa_final TYPE ty_final.
    DATA: lv_cdate TYPE datum .
    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
      ENTITY zhims_i_patient_reg ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_profile).

    LOOP AT it_profile INTO DATA(wa_patient).
      SELECT * FROM zopd_bill WHERE patient_id EQ @wa_patient-customerid INTO TABLE @DATA(it_opd).
      IF it_opd IS INITIAL.
        SELECT * FROM zipd_adm WHERE patient_id EQ @wa_patient-customerid INTO TABLE @DATA(it_adm).
      ELSE.
        SELECT * FROM zipd_adm WHERE patient_id EQ @wa_patient-customerid INTO TABLE @it_adm.

      ENDIF.

      IF it_opd IS NOT INITIAL OR it_adm IS NOT INITIAL.

*********************Patient Information*************************
        wa_final-patientname = |{ wa_patient-ztitle }| && | { wa_patient-concatenated_name }|.
        wa_final-uhid = wa_patient-customerid.
        wa_final-sex = wa_patient-zgender.

        DATA(obj_class) = NEW zdate_to_age(  ).

        lv_cdate = sys_date.
        obj_class->date_to_age( EXPORTING i_from_date = wa_patient-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
        e_year = e_years.
        e_month = e_months.
        e_day = e_days.

        SHIFT wa_patient-zage LEFT DELETING LEADING '0'.
        IF wa_patient-zdob IS NOT INITIAL.
          IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
            CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_final-age SEPARATED BY space.
          ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
            CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_final-age SEPARATED BY space.
          ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
            CONCATENATE e_day 'Day(s)' INTO wa_final-age SEPARATED BY space.
          ENDIF.
        ELSE.
          CONCATENATE wa_patient-zage wa_patient-zage_unit INTO wa_final-age SEPARATED BY space.
        ENDIF.
*********************End*****************************************


        LOOP AT it_opd INTO DATA(wa_opd).
          wa_dtl-date = wa_opd-zdate.
          wa_dtl-service = 'OPD'.

          SELECT SINGLE * FROM zclinic_book WHERE opd_id = @wa_opd-opd_bill  INTO @DATA(ls_opd_clinic).
          IF sy-subrc EQ 0.
            wa_dtl-consultant = ls_opd_clinic-docname.
            SELECT SINGLE attachment FROM zdoctor_sign WHERE doctorname = @ls_opd_clinic-docname INTO @wa_dtl-signature.
          ELSE.
            IF wa_opd-ext_doctor IS NOT INITIAL.
              wa_dtl-consultant = wa_opd-ext_doctor.
              SELECT SINGLE attachment FROM zdoctor_sign WHERE doctorname = @wa_opd-ext_doctor INTO @wa_dtl-signature.
            ELSEIF wa_opd-int_doctor IS NOT INITIAL.
              wa_dtl-consultant = wa_opd-int_doctor.
              SELECT SINGLE attachment FROM zdoctor_sign WHERE doctorname = @wa_opd-int_doctor INTO @wa_dtl-signature.
            ENDIF.
          ENDIF.

          wa_dtl-procedure = 'Not Applicable'.
******************Medication***************************
*          SELECT * FROM zopd_doc_pre_med WHERE opdbill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_medication).
*          IF it_medication IS NOT INITIAL.
*
*            LOOP AT it_medication INTO DATA(wa_medication).
*
*              IF sy-tabix EQ 1.
*                wa_dtl-medication = wa_medication-medcinname.
*              ELSE.
*                CONCATENATE wa_dtl-medication ',' wa_medication-medcinname INTO wa_dtl-medication.
*              ENDIF.
*            ENDLOOP.
*
*          ENDIF.

******************Diagnosis*****************************
          SELECT SINGLE * FROM zdental_pres WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_dental).
          IF wa_dtl-diagnosis IS INITIAL.
            wa_dtl-diagnosis = wa_dental-f_diagnosis.
          ELSE.
            CONCATENATE wa_dtl-diagnosis ',' wa_dental-f_diagnosis INTO wa_dtl-diagnosis.
          ENDIF.

          IF wa_final-allergies IS INITIAL.
            wa_allergies-allergies = wa_dental-allergy.
          ELSE.
            CONCATENATE wa_allergies-allergies ',' wa_dental-allergy INTO wa_allergies-allergies.
          ENDIF.

          SELECT * FROM zdental_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_dental_medi).
          IF it_dental_medi IS NOT INITIAL.

            LOOP AT it_dental_medi INTO DATA(wa_dental_medi).

              IF sy-tabix EQ 1.
                wa_dtl-medication = wa_dental_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_dental_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.


          """"""""" Antenatal """"""""""""""
          SELECT SINGLE * FROM zpresc_antenatal WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_antena).
          IF wa_antena IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_antena-pf_diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_antena-pf_diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_antena-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_antena-allergy INTO wa_allergies-allergies.
            ENDIF.

          ENDIF.

          SELECT * FROM zpresc_anten_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_antenal_medi).
          IF it_antenal_medi IS NOT INITIAL.

            LOOP AT it_antenal_medi INTO DATA(wa_antenal_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_antenal_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_antenal_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.
          ENDIF.

          """"""""""" Nephrology """"""""""""""
          SELECT SINGLE * FROM zpresc_nephro WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_nephro).
          IF wa_nephro IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_nephro-pf_diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_nephro-pf_diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_nephro-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_nephro-allergy INTO wa_allergies-allergies.
            ENDIF.

          ENDIF.
          SELECT * FROM zpresc_neph_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_nephro_medi).
          IF it_nephro_medi IS NOT INITIAL.

            LOOP AT it_nephro_medi INTO DATA(wa_nephro_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_nephro_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_nephro_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.
          """"""""" Obstetric""""""""""""""""
          SELECT SINGLE * FROM zpresc_obst_gyno WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_obst).
          IF wa_obst IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_obst-pf_diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_obst-pf_diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_obst-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_obst-allergy INTO wa_allergies-allergies.
            ENDIF.

          ENDIF.

          SELECT * FROM zpresc_gyno_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_gyno_medi).
          IF it_gyno_medi IS NOT INITIAL.

            LOOP AT it_gyno_medi INTO DATA(wa_gyno_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_gyno_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_gyno_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.
          """"""""" Orthopedic""""""""""""""""
          SELECT SINGLE * FROM zpresc_ortho WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_ortho).
          IF wa_ortho IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_ortho-pf_diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_ortho-pf_diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_ortho-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_ortho-allergy INTO wa_allergies-allergies.
            ENDIF.

          ENDIF.

          SELECT * FROM zorthop_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_orthop_medi).
          IF it_orthop_medi IS NOT INITIAL.

            LOOP AT it_orthop_medi INTO DATA(wa_orthop_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_orthop_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_orthop_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Paediatrics""""""""""""""""
          SELECT SINGLE * FROM zpresc_paedia WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_paedia).
          IF wa_paedia IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_paedia-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_paedia-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_paedia-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_paedia-allergy INTO wa_allergies-allergies.
            ENDIF.

          ENDIF.

          SELECT * FROM zpaediat_medc WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_paediat_medi).
          IF it_paediat_medi IS NOT INITIAL.

            LOOP AT it_paediat_medi INTO DATA(wa_paediat_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_paediat_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_paediat_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Plastic""""""""""""""""
          SELECT SINGLE * FROM zpresc_plastic WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_plastic).
          IF wa_plastic IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_plastic-prov_final_dia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_plastic-prov_final_dia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_plastic-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_plastic-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zplastic_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_plastic_medi).
          IF it_plastic_medi IS NOT INITIAL.

            LOOP AT it_plastic_medi INTO DATA(wa_plastic_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_plastic_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_plastic_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Psychiatry""""""""""""""""
          SELECT SINGLE * FROM zpresc_psych WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_psych).
          IF wa_psych IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_psych-pro_diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_psych-pro_diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_psych-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_psych-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zpsych_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_psych_medi).
          IF it_psych_medi IS NOT INITIAL.

            LOOP AT it_psych_medi INTO DATA(wa_psych_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_psych_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_psych_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.
          """"""""" Ent""""""""""""""""
          SELECT SINGLE * FROM zent_pres WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_ent).
          IF wa_ent IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_ent-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_ent-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_ent-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_ent-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zent_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_ent_medi).
          IF it_ent_medi IS NOT INITIAL.

            LOOP AT it_ent_medi INTO DATA(wa_ent_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_ent_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_ent_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.
          """"""""" Gensurgery""""""""""""""""
          SELECT SINGLE * FROM zgensurgery_pres WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_gensur).
          IF wa_gensur IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_gensur-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_gensur-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_gensur-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_gensur-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zgs_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_gs_medi).
          IF it_gs_medi IS NOT INITIAL.

            LOOP AT it_gs_medi INTO DATA(wa_gs_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_gs_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_gs_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Meedicine""""""""""""""""
          SELECT SINGLE * FROM zmedicine_pres WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_medicine).
          IF wa_medicine IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_medicine-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_medicine-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_medicine-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_medicine-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zgmed_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_medicine_medi).
          IF it_medicine_medi IS NOT INITIAL.

            LOOP AT it_medicine_medi INTO DATA(wa_medicine_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_medicine_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_medicine_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Neonatology""""""""""""""""
          SELECT SINGLE * FROM zneonatology_p WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_neona).
          IF wa_neona IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_neona-provdia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_neona-provdia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_neona-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_neona-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zneon_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_neonatology_medi).
          IF it_neonatology_medi IS NOT INITIAL.

            LOOP AT it_neonatology_medi INTO DATA(wa_neonatology_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_neonatology_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_neonatology_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Neurology""""""""""""""""
          SELECT SINGLE * FROM zneurology_pres WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_neurology).
          IF wa_neurology IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_neurology-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_neurology-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_neurology-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_neurology-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zneur_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_neurology_medi).
          IF it_neurology_medi IS NOT INITIAL.

            LOOP AT it_neurology_medi INTO DATA(wa_neurology_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_neurology_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_neurology_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Neurosurgery""""""""""""""""
          SELECT SINGLE * FROM zneurosurg_pres WHERE opdbill EQ @wa_opd-opd_bill INTO @DATA(wa_neurosurgery).
          IF wa_neurosurgery IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_neurosurgery-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_neurosurgery-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.
            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_neurosurgery-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_neurosurgery-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zneurs_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_neurosurgery_medi).
          IF it_neurosurgery_medi IS NOT INITIAL.

            LOOP AT it_neurosurgery_medi INTO DATA(wa_neurosurgery_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_neurosurgery_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_neurosurgery_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Cardiology""""""""""""""""
          SELECT SINGLE * FROM zcardiology WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_cardiology).
          IF wa_cardiology IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_cardiology-zpro_dia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_cardiology-zpro_dia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_cardiology-zallergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_cardiology-zallergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zopd_cardio_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_cardiology_medi).
          IF it_cardiology_medi IS NOT INITIAL.

            LOOP AT it_cardiology_medi INTO DATA(wa_cardiology_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_cardiology_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_cardiology_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Cardio-Thoracic""""""""""""""""
          SELECT SINGLE * FROM zopd_card_thaor WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_cardio_thora).
          IF wa_cardio_thora IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_cardio_thora-zpro_dia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_cardio_thora-zpro_dia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_cardio_thora-zallergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_cardio_thora-zallergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zopd_card_th_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_cardio_thora_medi).
          IF it_cardio_thora_medi IS NOT INITIAL.

            LOOP AT it_cardio_thora_medi INTO DATA(wa_cardio_thora_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_cardio_thora_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_cardio_thora_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Dermatology""""""""""""""""
          SELECT SINGLE * FROM zdermatology WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_dermatology).
          IF wa_dermatology IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_dermatology-zpro_dia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_dermatology-zpro_dia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_dermatology-zallregy_pro.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_dermatology-zallregy_pro INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zderma_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_derma_medi).
          IF it_derma_medi IS NOT INITIAL.

            LOOP AT it_derma_medi INTO DATA(wa_derma_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_derma_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_derma_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Endocrinology""""""""""""""""
          SELECT SINGLE * FROM zopd_endocrino WHERE opd_bill EQ @wa_opd-opd_bill INTO @DATA(wa_endocri).
          IF wa_endocri IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_endocri-zpro_dia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_endocri-zpro_dia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_endocri-zallregy_pro.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_endocri-zallregy_pro INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zendocrino_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_endrocri_medi).
          IF it_endrocri_medi IS NOT INITIAL.

            LOOP AT it_endrocri_medi INTO DATA(wa_endocri_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_endocri_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_endocri_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Ophthalmology""""""""""""""""
          SELECT SINGLE * FROM zeye_pres WHERE opdbill EQ @wa_opd-opd_bill INTO @DATA(wa_ophthal).
          IF wa_ophthal IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_ophthal-diagnosis.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_ophthal-diagnosis INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_ophthal-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_ophthal-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zeye_pres_med WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_ophthal_medi).
          IF it_ophthal_medi IS NOT INITIAL.

            LOOP AT it_ophthal_medi INTO DATA(wa_ophthal_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_ophthal_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_ophthal_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Oncology""""""""""""""""
          SELECT SINGLE * FROM zopd_oncology WHERE opdbill EQ @wa_opd-opd_bill INTO @DATA(wa_oncology).
          IF wa_oncology IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_oncology-provdia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_oncology-provdia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_oncology-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_oncology-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zoncology_medc WHERE opd_bill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_oncology_medi).
          IF it_oncology_medi IS NOT INITIAL.

            LOOP AT it_oncology_medi INTO DATA(wa_oncology_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_oncology_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_oncology_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Pulmonology""""""""""""""""
          SELECT SINGLE * FROM zopd_pulmonology WHERE opdbill EQ @wa_opd-opd_bill INTO @DATA(wa_pulmonology).
          IF wa_pulmonology IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_pulmonology-provdia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_pulmonology-provdia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_pulmonology-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_pulmonology-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zopd_pulmono_med WHERE opdbill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_pulmono_medi).
          IF it_pulmono_medi IS NOT INITIAL.

            LOOP AT it_pulmono_medi INTO DATA(wa_pulmono_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_pulmono_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_pulmono_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.

          """"""""" Urology""""""""""""""""
          SELECT SINGLE * FROM zopd_urology WHERE opdbill EQ @wa_opd-opd_bill INTO @DATA(wa_urology).
          IF wa_urology IS NOT INITIAL.
            IF wa_dtl-diagnosis IS INITIAL.
              wa_dtl-diagnosis = wa_urology-provdia.
            ELSE.
              CONCATENATE wa_dtl-diagnosis ',' wa_urology-provdia INTO wa_dtl-diagnosis.
            ENDIF.

            IF wa_final-allergies IS INITIAL.
              wa_allergies-allergies = wa_urology-allergy.
            ELSE.
              CONCATENATE wa_allergies-allergies ',' wa_urology-allergy INTO wa_allergies-allergies.
            ENDIF.
          ENDIF.

          SELECT * FROM zopd_urology_med WHERE opdbill EQ @wa_opd-opd_bill INTO TABLE @DATA(it_urology_medi).
          IF it_urology_medi IS NOT INITIAL.

            LOOP AT it_urology_medi INTO DATA(wa_urology_medi).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_urology_medi-medcinname.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_urology_medi-medcinname INTO wa_dtl-medication.
              ENDIF.
            ENDLOOP.

          ENDIF.


          APPEND wa_dtl TO it_dtl.
          CLEAR: wa_dtl.

          APPEND wa_allergies TO it_allergies.
          CLEAR: wa_allergies.

        ENDLOOP.
******************IPD******************************
        LOOP AT it_adm INTO DATA(wa_adm).
          wa_dtl-date = wa_adm-eff_date.
          wa_dtl-service = 'IPD'.
          IF wa_adm-adm_under IS NOT INITIAL.
            wa_dtl-consultant =   wa_adm-adm_under.
            SELECT SINGLE attachment FROM zdoctor_sign WHERE doctorname = @wa_adm-adm_under INTO @wa_dtl-signature.
          ELSEIF wa_adm-adm_under2 IS NOT INITIAL.
            wa_dtl-consultant =   wa_adm-adm_under2.
            SELECT SINGLE attachment FROM zdoctor_sign WHERE doctorname = @wa_adm-adm_under2 INTO @wa_dtl-signature.
          ELSEIF wa_adm-adm_under3 IS NOT INITIAL.
            wa_dtl-consultant =   wa_adm-adm_under3.
            SELECT SINGLE attachment FROM zdoctor_sign WHERE doctorname = @wa_adm-adm_under3 INTO @wa_dtl-signature.
          ENDIF.

          SELECT SINGLE * FROM zhims_i_ipd_disch_summ WHERE adm_id EQ @wa_adm-adm_id INTO  @DATA(wa_summary).
          IF sy-subrc EQ 0.
            wa_dtl-diagnosis = wa_summary-diag.
          ENDIF.
*******************Medication*******************************
          SELECT * FROM zipd_disch_med WHERE adm_id EQ @wa_adm-adm_id INTO TABLE @DATA(it_ip_medicine).
          IF sy-subrc EQ 0.

            LOOP AT it_ip_medicine INTO DATA(wa_ip_medicine).

              IF wa_dtl-medication IS INITIAL.
                wa_dtl-medication = wa_ip_medicine-molecule.
              ELSE.
                CONCATENATE wa_dtl-medication ',' wa_ip_medicine-molecule INTO wa_dtl-medication.
              ENDIF.

            ENDLOOP.
          ENDIF.
*************************end*******************************
          SELECT * FROM zipd_surg_hdr WHERE admid EQ @wa_adm-adm_id INTO TABLE @DATA(it_surgical).
          IF sy-subrc EQ 0.
            LOOP AT it_surgical INTO DATA(wa_surgical).
              IF wa_dtl-procedure IS INITIAL.
                wa_dtl-procedure = wa_surgical-des.
              ELSE.
                CONCATENATE wa_dtl-procedure ',' wa_surgical-des INTO wa_dtl-procedure.
              ENDIF.
            ENDLOOP.
          ENDIF.

          APPEND wa_dtl TO it_dtl.
          CLEAR: wa_dtl.

        ENDLOOP.

        wa_footer-communica_diseases = 'Not Applicable'.
        SORT it_dtl BY date ASCENDING.
        MOVE-CORRESPONDING it_dtl TO wa_final-dtl.
        MOVE-CORRESPONDING it_allergies TO wa_final-allergies.
        MOVE-CORRESPONDING it_footer TO wa_final-footer.

        DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        CALL TRANSFORMATION zpat_profile_trans SOURCE root = wa_final  RESULT XML lo_xml_conv2.

        DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).


        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination_pres) =
cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

            DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

            "adding headers
            DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
            lo_web_http_request_pres->set_header_fields( VALUE #(
            (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'token_type' value = 'bearer' )
             ) ).


            " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
            lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
            i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
            lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


            DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
            DATA(http_status_code_pres) = http_response_pres->get_status( ).
            DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


            DATA(cookies_pres) = http_response_pres->get_cookies(  ).
            DATA(http_response_body_pres) =  http_response_pres->get_text( ).

            http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                  ).
            LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
              lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                          i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
            ENDLOOP.
            lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

            "set request method and execute request
            DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
            DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
            DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
            DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

        LOOP AT itab_pres INTO DATA(ls_tab_pres).

          IF sy-tabix EQ 1.
            SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
            DATA(w_len_pres) = strlen( ls_tab_pres ).
            w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
            DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
            CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

          ENDIF.

        ENDLOOP.
**********************************************************************
*                           Call Adobe Form
**********************************************************************

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2_pres) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/patient_profile' ).

            "create HTTP client by destination
            DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

            "adding headers
            DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
            lo_web_http_request2_pres->set_header_fields( VALUE #(
            (  name = if_web_http_header=>authorization value = bearer_token_pres )
            (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
            (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
            (  name = 'DataServiceVersion' value = '2.0' )
            (  name = if_web_http_header=>accept value = 'application/json' )
             ) ).

            "set request method and execute request
            DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
            DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


            DATA lr_data_pres TYPE REF TO data.
            lr_data_pres = /ui2/cl_json=>generate(
              json        = lv_response2_pres
              pretty_name = /ui2/cl_json=>pretty_mode-camel_case
            ).
            IF lr_data_pres IS BOUND.
              ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
              __json2abap2(
                EXPORTING
                  ir_input_data = <data3>
                CHANGING
                  cr_abap_data  = rs_form
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination3_pres) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/patient_profile/templates/patient_profile' ).

            "create HTTP client by destination
            DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

            "adding headers
            DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
            lo_web_http_request3_pres->set_header_fields( VALUE #(
            (  name = 'Authorization' value = bearer_token_pres )
            (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
            (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
            (  name = 'DataServiceVersion' value = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'Content-Type' value = 'application/json' )
             ) ).

            TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
              CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

            ENDTRY.
            "set request method and execute request
            TRY.
                DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
              CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

            ENDTRY.
            DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        DATA lr_data4 TYPE REF TO data.
        lr_data4 = /ui2/cl_json=>generate(
          json        = lv_response3_pres
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data4 IS BOUND.
          ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
          __json2abap2(
            EXPORTING
              ir_input_data = <data4>
            CHANGING
              cr_abap_data  = rs_template
          ).
        ENDIF.
**********************************************************************
        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*               iv_pq_name      = 'PRINT_QUEUE'
                iv_xml_data     = ls_output_pres
                iv_xdp_layout   = rs_template-xdp_template
                is_options      = VALUE #(
                  trace_level = 4 "Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace)
                ev_pdf          = DATA(lv_pdf)
*               ev_pages        = DATA(lv_pages)
            ).

          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.

        wa_patient-ppattachment = lv_pdf.
        wa_patient-ppmimetype = 'APPLICATION/PDF'.

        CONCATENATE wa_patient-customerid '.PDF' INTO wa_patient-ppfilename.

        MODIFY it_profile FROM wa_patient TRANSPORTING ppattachment ppmimetype ppfilename WHERE customerid EQ wa_patient-customerid.

        MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
        ENTITY zhims_i_patient_reg
        UPDATE FIELDS ( ppattachment ppmimetype ppfilename )
        WITH CORRESPONDING #( it_profile )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).


      ELSE.
        DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.

        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Data not found, please select another patient| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

        APPEND reported_patient  TO reported-zhims_i_patient_reg.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD setcountry.
    DATA: lv_country TYPE zcountry.
    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
       ENTITY zhims_i_patient_reg ALL FIELDS
       WITH CORRESPONDING #( keys )
       RESULT DATA(it_final).

    LOOP AT it_final INTO DATA(ls_final).
      IF ls_final-zpattype = 'Domestic'.
        lv_country = 'India'.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
      ENTITY zhims_i_patient_reg
      UPDATE FIELDS ( zcountry )
      WITH VALUE #( (
                         %key        = ls_final-%key
                         %is_draft   = ls_final-%is_draft
                         zcountry = lv_country

                         %control = VALUE #(
                         zcountry   = if_abap_behv=>mk-on

                   ) ) ) .

    ENDLOOP.

  ENDMETHOD.

  METHOD __json2abap2.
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

  METHOD updated_data_api.
    TYPES: BEGIN OF ty_path_lab,
             pcode       TYPE c LENGTH 10,
             title       TYPE c LENGTH 10,
             fname       TYPE c LENGTH 50,
             mname       TYPE c LENGTH 50,
             lname       TYPE c LENGTH 50,
             gender      TYPE c LENGTH 1,
             dateofbirth TYPE c LENGTH 8,
             age         TYPE c LENGTH 4,
             age_unit    TYPE c LENGTH 10,
             mobile_no   TYPE c LENGTH 10,
             emailid     TYPE c LENGTH 100,
             address     TYPE c LENGTH 255,
             plant       TYPE c LENGTH 10,
             blood_grp   TYPE c LENGTH 5,
             pattype     TYPE c LENGTH 20,
             country     TYPE c LENGTH 60,
             aadhar_no   TYPE c LENGTH 12,
             passport    TYPE c LENGTH 10,
             card_assg   TYPE c LENGTH 20,
             reg_typ     TYPE c LENGTH 20,
           END OF ty_path_lab.

    TYPES: BEGIN OF ty_final,
             limsauthkey TYPE c LENGTH 13,
             data        TYPE ty_path_lab,
           END OF ty_final.

    DATA: wa_final TYPE ty_final.
    DATA: wa_path_lab TYPE ty_path_lab,
          lv_url      TYPE string.      "07-04-2026
    DATA: ls_api_log TYPE zpat_api_log. "07-04-2026
    DATA reported_patient LIKE LINE OF reported-zhims_i_patient_reg.
*    DATA failed_patient LIKE LINE OF failed-zhims_i_patient_reg.
    CLEAR reported_patient.
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.

    READ ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
    ENTITY zhims_i_patient_reg ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_final_lab).

    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_path_lab>).

      SELECT SINGLE @abap_true
      FROM zhims_i_patient_reg
      WHERE customerid = @<fs_path_lab>-customerid
      INTO @DATA(lv_exists).

      IF lv_exists IS NOT INITIAL.
        DATA(l_update) = 'X'.
      ENDIF.

      CONCATENATE <fs_path_lab>-zstr_adr <fs_path_lab>-zlocality <fs_path_lab>-zps
       <fs_path_lab>-zcity <fs_path_lab>-zpin_code INTO wa_path_lab-address SEPARATED BY space.

      IF <fs_path_lab>-zgender = 'MALE'.
        wa_path_lab-gender = 'M'.
      ELSEIF <fs_path_lab>-zgender = 'FEMALE'.
        wa_path_lab-gender = 'F'.
      ENDIF.

      SHIFT <fs_path_lab>-zage  LEFT DELETING LEADING '0'.

      wa_path_lab-pcode             = <fs_path_lab>-customerid.
      wa_path_lab-title             = <fs_path_lab>-ztitle.
      wa_path_lab-fname             = <fs_path_lab>-zfname.
      wa_path_lab-mname             = <fs_path_lab>-zmname.
      wa_path_lab-lname             = <fs_path_lab>-zlname.
      wa_path_lab-dateofbirth       = <fs_path_lab>-zdob.
      wa_path_lab-age               = <fs_path_lab>-zage.
      wa_path_lab-age_unit          = <fs_path_lab>-zage_unit.
      wa_path_lab-mobile_no         = <fs_path_lab>-zmob.
      wa_path_lab-emailid           = <fs_path_lab>-zemail.
      wa_path_lab-blood_grp        = <fs_path_lab>-zblood_grp.
      wa_path_lab-pattype          = <fs_path_lab>-zpattype.
      wa_path_lab-country          = <fs_path_lab>-zcountry.
      wa_path_lab-aadhar_no        = <fs_path_lab>-zaadhar_no.
      wa_path_lab-passport         = <fs_path_lab>-zpassport.
      wa_path_lab-card_assg        = <fs_path_lab>-zcard_assgn.
      wa_path_lab-reg_typ          = <fs_path_lab>-zreg_typ.


      IF to_upper( <fs_path_lab>-zloc_detl ) = 'KOLKATA'.
        wa_path_lab-plant             = 'KL01'.
      ELSEIF to_upper( <fs_path_lab>-zloc_detl ) = 'SILIGURI'.
        wa_path_lab-plant             = 'SL01'.
      ENDIF.


      ls_api_log-patientid         = <fs_path_lab>-zpatient_id.
      ls_api_log-customerid      = <fs_path_lab>-customerid.

      IF l_update = 'X'.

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

        lv_url = 'http://115.243.59.41:8080/api/PatientRegistration'.
        ls_api_log-url = lv_url.

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination) =
*            cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/PatientRegistration' ).
              cl_http_destination_provider=>create_by_url( lv_url ).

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

            " --- UPDATED: Save API Log with New Fields ---
            IF ls_api_log IS NOT INITIAL.
              MODIFY ENTITIES OF zhims_i_patient_reg IN LOCAL MODE
               ENTITY zhims_i_patient_reg
                 CREATE BY \_log
                   AUTO FILL CID
                   " Added fields: StatusCode, ResponseText
                   FIELDS ( patientid customerid  zdate ztime url json
                   flag systemdate systemtime  statuscode triggered responsetext zcreatedby )
                   WITH VALUE #(
                    FOR ls_c IN it_final_lab WHERE ( zpatient_id = <fs_path_lab>-zpatient_id )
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
                             triggered    = 'UPDATE E-MED CARD'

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

*        IF response IS NOT INITIAL.
*
*          MODIFY ENTITY IN LOCAL MODE zhims_i_patient_reg
*          UPDATE FIELDS ( boolean )
*          WITH VALUE #( FOR ls_reg IN it_final_lab (
*                          %key = ls_reg-%key
*                          %is_draft = ls_reg-%is_draft
*                          boolean = 'X'
*                      %control = VALUE #(
*                     boolean     = if_abap_behv=>mk-on
*                    ) ) )
*                     FAILED DATA(api_failed)
*                    REPORTED DATA(api_reported) .
*
*        ENDIF.

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
*       EXCEPTION CASE
*            LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_err_item>) WHERE zpatient_id  = <fs_path_lab>-zpatient_id.
            APPEND VALUE #(
              %tky = <fs_path_lab>-%tky
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'API Connection Error.'
                     )
            ) TO reported-zhims_i_patient_reg.
*            ENDLOOP.
        ENDTRY.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
