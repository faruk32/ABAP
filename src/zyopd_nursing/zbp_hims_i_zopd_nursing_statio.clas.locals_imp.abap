CLASS lhc_zhims_i_zopd_nursing_stati DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zopd_nursing_station RESULT result.
    METHODS calculatebmi FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_nursing_station~calculatebmi.
    METHODS opdbilldata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_nursing_station~opdbilldata.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zopd_nursing_station RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zopd_nursing_station RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_zopd_nursing_stati IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD calculatebmi.

    DATA : lv_bmi TYPE zhims_i_zopd_nursing_station-bmi.

    READ ENTITIES OF zhims_i_zopd_nursing_station IN LOCAL MODE
    ENTITY zhims_i_zopd_nursing_station ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_nursing).

    LOOP AT it_nursing INTO DATA(wa_nurse).
      IF wa_nurse-weight IS NOT INITIAL AND wa_nurse-height IS NOT INITIAL
      AND wa_nurse-weight NE 'NA' AND wa_nurse-height NE 'NA'.
        lv_bmi = ( wa_nurse-weight ) / ( ( wa_nurse-height / 100 )  * ( wa_nurse-height / 100 ) ).
      ENDIF.
      MODIFY ENTITIES OF zhims_i_zopd_nursing_station IN LOCAL MODE
      ENTITY zhims_i_zopd_nursing_station
      UPDATE FIELDS ( bmi )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      bmi = lv_bmi
                      %control-bmi = if_abap_behv=>mk-on ) ).

    ENDLOOP.

  ENDMETHOD.

  METHOD opdbilldata.
    READ ENTITIES OF zhims_i_zopd_nursing_station IN LOCAL MODE
    ENTITY zhims_i_zopd_nursing_station ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).

      MODIFY ENTITIES OF zhims_i_zopd_nursing_station IN LOCAL MODE
      ENTITY zhims_i_zopd_nursing_station
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      opddate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
                      doctorid         = ls_pat_detl-doctorid
                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      opddate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
                      doctorid         = if_abap_behv=>mk-on

                       ) ) ).

    ENDLOOP.




  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDNURSING'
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
    WHERE appname = 'OPDNURSING'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_zopd_nursing_station IN LOCAL MODE
    ENTITY zhims_i_zopd_nursing_station ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill
        INTO @DATA(nurse_db).
      APPEND VALUE #(
            %tky = wa_nurse-%tky

            %update = COND #( WHEN ls_auth-updateflag = abap_true OR nurse_db IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )
            %action-edit = COND #( WHEN ls_auth-updateflag = abap_true OR nurse_db IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )
            %delete = COND #( WHEN ls_auth-deleteflag = abap_true OR nurse_db IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )
            ) TO result.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""mk ensetu

CLASS lsc_zhims_i_zopd_nursing_stati DEFINITION INHERITING FROM cl_abap_behavior_saver.
      PROTECTED SECTION.

    METHODS save_modified REDEFINITION.
ENDCLASS.


CLASS lsc_zhims_i_zopd_nursing_stati IMPLEMENTATION.

        METHOD save_modified.

        DATA: zopd_nurse_presc       TYPE STANDARD TABLE OF zopd_nurse_presc,
              zopd_nursing_log_create    TYPE STANDARD TABLE OF zopd_nurse_log,
              zopd_nursing_log_update    TYPE STANDARD TABLE OF zopd_nurse_log,
              zopd_nursing_log_delete    TYPE STANDARD TABLE OF zopd_nurse_log,
              ls_zopd_nursing_log_update TYPE zopd_nurse_log.

         DATA: ztime TYPE tzntstmps.
         DATA: lv_object TYPE c LENGTH 10  VALUE  'ZOPD_NURSE'.
         DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
         DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
               lv_year     TYPE n LENGTH 4 VALUE 2025.

         DATA: lv_number            TYPE n LENGTH 20,
               lv_returned_quantity TYPE n LENGTH 20.

        IF  create-zhims_i_zopd_nursing_station IS NOT INITIAL.

      zopd_nurse_presc = CORRESPONDING #( create-zhims_i_zopd_nursing_station ).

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

 LOOP AT zopd_nurse_presc ASSIGNING FIELD-SYMBOL(<zhims_i_opdnursinglog_create>).

  GET TIME STAMP FIELD ztime.

  ls_zopd_nursing_log_update-opdbill            = <zhims_i_opdnursinglog_create>-opdbill.
  ls_zopd_nursing_log_update-patientname        = <zhims_i_opdnursinglog_create>-patientname.
  ls_zopd_nursing_log_update-logid              = lv_number.
  ls_zopd_nursing_log_update-gender             = <zhims_i_opdnursinglog_create>-gender.
  ls_zopd_nursing_log_update-patientid          = <zhims_i_opdnursinglog_create>-patientid.
  ls_zopd_nursing_log_update-opddate            = <zhims_i_opdnursinglog_create>-opddate.
  ls_zopd_nursing_log_update-doctorname         = <zhims_i_opdnursinglog_create>-doctorname.
  ls_zopd_nursing_log_update-doctorid           = <zhims_i_opdnursinglog_create>-doctorid.
  ls_zopd_nursing_log_update-bodytemp           = <zhims_i_opdnursinglog_create>-bodytemp.
  ls_zopd_nursing_log_update-bodypres           = <zhims_i_opdnursinglog_create>-bodypres.
  ls_zopd_nursing_log_update-resprate           = <zhims_i_opdnursinglog_create>-resprate.
  ls_zopd_nursing_log_update-height             = <zhims_i_opdnursinglog_create>-height.
  ls_zopd_nursing_log_update-weight             = <zhims_i_opdnursinglog_create>-weight.
  ls_zopd_nursing_log_update-spo2               = <zhims_i_opdnursinglog_create>-spo2.
  ls_zopd_nursing_log_update-pulse              = <zhims_i_opdnursinglog_create>-pulse.
  ls_zopd_nursing_log_update-capbldgluco        = <zhims_i_opdnursinglog_create>-capbldgluco.
  ls_zopd_nursing_log_update-bmi                = <zhims_i_opdnursinglog_create>-bmi.
  ls_zopd_nursing_log_update-headcircum         = <zhims_i_opdnursinglog_create>-headcircum.
  ls_zopd_nursing_log_update-bodysur            = <zhims_i_opdnursinglog_create>-bodysur.
  ls_zopd_nursing_log_update-painscore          = <zhims_i_opdnursinglog_create>-painscore.
  ls_zopd_nursing_log_update-emrnote            = <zhims_i_opdnursinglog_create>-emrnote.
  ls_zopd_nursing_log_update-zcreatedby         = <zhims_i_opdnursinglog_create>-zcreatedby.
  ls_zopd_nursing_log_update-zcreatedat         = <zhims_i_opdnursinglog_create>-zcreatedat.
  ls_zopd_nursing_log_update-zchngdby           = sy-uname.
  ls_zopd_nursing_log_update-changing_operation = 'CREATE'.
  ls_zopd_nursing_log_update-zlcllastchanged    = <zhims_i_opdnursinglog_create>-zlcllastchanged.
  ls_zopd_nursing_log_update-zlastchanged       = <zhims_i_opdnursinglog_create>-zlastchanged.
  ls_zopd_nursing_log_update-zchangeat          = ztime.

  APPEND ls_zopd_nursing_log_update TO zopd_nursing_log_create.

ENDLOOP.
      IF zopd_nursing_log_create IS NOT INITIAL.
        INSERT zopd_nurse_log FROM TABLE @zopd_nursing_log_create.
      ENDIF.
      ENDIF.




       IF  update-zhims_i_zopd_nursing_station IS NOT INITIAL.



      zopd_nurse_presc = CORRESPONDING #( update-zhims_i_zopd_nursing_station ).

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

 LOOP AT zopd_nurse_presc ASSIGNING FIELD-SYMBOL(<zhims_i_opdnursinglog_update>).

  GET TIME STAMP FIELD ztime.

  ls_zopd_nursing_log_update-opdbill            = <zhims_i_opdnursinglog_update>-opdbill.
  ls_zopd_nursing_log_update-patientname        = <zhims_i_opdnursinglog_update>-patientname.
  ls_zopd_nursing_log_update-logid              = lv_number.
  ls_zopd_nursing_log_update-gender             = <zhims_i_opdnursinglog_update>-gender.
  ls_zopd_nursing_log_update-patientid          = <zhims_i_opdnursinglog_update>-patientid.
  ls_zopd_nursing_log_update-opddate            = <zhims_i_opdnursinglog_update>-opddate.
  ls_zopd_nursing_log_update-doctorname         = <zhims_i_opdnursinglog_update>-doctorname.
  ls_zopd_nursing_log_update-doctorid           = <zhims_i_opdnursinglog_update>-doctorid.
  ls_zopd_nursing_log_update-bodytemp           = <zhims_i_opdnursinglog_update>-bodytemp.
  ls_zopd_nursing_log_update-bodypres           = <zhims_i_opdnursinglog_update>-bodypres.
  ls_zopd_nursing_log_update-resprate           = <zhims_i_opdnursinglog_update>-resprate.
  ls_zopd_nursing_log_update-height             = <zhims_i_opdnursinglog_update>-height.
  ls_zopd_nursing_log_update-weight             = <zhims_i_opdnursinglog_update>-weight.
  ls_zopd_nursing_log_update-spo2               = <zhims_i_opdnursinglog_update>-spo2.
  ls_zopd_nursing_log_update-pulse              = <zhims_i_opdnursinglog_update>-pulse.
  ls_zopd_nursing_log_update-capbldgluco        = <zhims_i_opdnursinglog_update>-capbldgluco.
  ls_zopd_nursing_log_update-bmi                = <zhims_i_opdnursinglog_update>-bmi.
  ls_zopd_nursing_log_update-headcircum         = <zhims_i_opdnursinglog_update>-headcircum.
  ls_zopd_nursing_log_update-bodysur            = <zhims_i_opdnursinglog_update>-bodysur.
  ls_zopd_nursing_log_update-painscore          = <zhims_i_opdnursinglog_update>-painscore.
  ls_zopd_nursing_log_update-emrnote            = <zhims_i_opdnursinglog_update>-emrnote.
*  ls_zopd_nursing_log_update-zcreatedby         = <zhims_i_opdnursinglog_update>-zcreatedby.
*  ls_zopd_nursing_log_update-zcreatedat         = <zhims_i_opdnursinglog_update>-zcreatedat.
  ls_zopd_nursing_log_update-zchngdby           = sy-uname.
  ls_zopd_nursing_log_update-changing_operation = 'UPDATE'.
  ls_zopd_nursing_log_update-zlcllastchanged    = <zhims_i_opdnursinglog_update>-zlcllastchanged.
  ls_zopd_nursing_log_update-zlastchanged       = <zhims_i_opdnursinglog_update>-zlastchanged.
  ls_zopd_nursing_log_update-zchangeat          = ztime.

  APPEND ls_zopd_nursing_log_update TO zopd_nursing_log_update.

ENDLOOP.

      IF zopd_nursing_log_update IS NOT INITIAL.
        INSERT zopd_nurse_log FROM TABLE @zopd_nursing_log_update.
      ENDIF.

      ENDIF.


       IF  delete-zhims_i_zopd_nursing_station IS NOT INITIAL.
            CLEAR: ls_zopd_nursing_log_update.
            zopd_nurse_presc = CORRESPONDING #( delete-zhims_i_zopd_nursing_station ).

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


        LOOP AT zopd_nurse_presc ASSIGNING FIELD-SYMBOL(<zhims_i_opdnursinglog_delete>).

  GET TIME STAMP FIELD ztime.

  ls_zopd_nursing_log_update-opdbill            = <zhims_i_opdnursinglog_delete>-opdbill.
  ls_zopd_nursing_log_update-patientname        = <zhims_i_opdnursinglog_delete>-patientname.
  ls_zopd_nursing_log_update-logid              = lv_number.
  ls_zopd_nursing_log_update-gender             = <zhims_i_opdnursinglog_delete>-gender.
  ls_zopd_nursing_log_update-patientid          = <zhims_i_opdnursinglog_delete>-patientid.
  ls_zopd_nursing_log_update-opddate            = <zhims_i_opdnursinglog_delete>-opddate.
  ls_zopd_nursing_log_update-doctorname         = <zhims_i_opdnursinglog_delete>-doctorname.
  ls_zopd_nursing_log_update-doctorid           = <zhims_i_opdnursinglog_delete>-doctorid.
  ls_zopd_nursing_log_update-bodytemp           = <zhims_i_opdnursinglog_delete>-bodytemp.
  ls_zopd_nursing_log_update-bodypres           = <zhims_i_opdnursinglog_delete>-bodypres.
  ls_zopd_nursing_log_update-resprate           = <zhims_i_opdnursinglog_delete>-resprate.
  ls_zopd_nursing_log_update-height             = <zhims_i_opdnursinglog_delete>-height.
  ls_zopd_nursing_log_update-weight             = <zhims_i_opdnursinglog_delete>-weight.
  ls_zopd_nursing_log_update-spo2               = <zhims_i_opdnursinglog_delete>-spo2.
  ls_zopd_nursing_log_update-pulse              = <zhims_i_opdnursinglog_delete>-pulse.
  ls_zopd_nursing_log_update-capbldgluco        = <zhims_i_opdnursinglog_delete>-capbldgluco.
  ls_zopd_nursing_log_update-bmi                = <zhims_i_opdnursinglog_delete>-bmi.
  ls_zopd_nursing_log_update-headcircum         = <zhims_i_opdnursinglog_delete>-headcircum.
  ls_zopd_nursing_log_update-bodysur            = <zhims_i_opdnursinglog_delete>-bodysur.
  ls_zopd_nursing_log_update-painscore          = <zhims_i_opdnursinglog_delete>-painscore.
  ls_zopd_nursing_log_update-emrnote            = <zhims_i_opdnursinglog_delete>-emrnote.
*  ls_zopd_nursing_log_update-zcreatedby         = <zhims_i_opdnursinglog_delete>-zcreatedby.
*  ls_zopd_nursing_log_update-zcreatedat         = <zhims_i_opdnursinglog_delete>-zcreatedat.
  ls_zopd_nursing_log_update-zchngdby           = sy-uname.
  ls_zopd_nursing_log_update-changing_operation = 'DELETE'.
*  ls_zopd_nursing_log_update-zlcllastchanged    = <zhims_i_opdnursinglog_delete>-zlcllastchanged.
*  ls_zopd_nursing_log_update-zlastchanged       = <zhims_i_opdnursinglog_delete>-zlastchanged.
  ls_zopd_nursing_log_update-zchangeat          = ztime.

  APPEND ls_zopd_nursing_log_update TO zopd_nursing_log_delete.

ENDLOOP.
         IF zopd_nursing_log_delete IS NOT INITIAL.
        INSERT zopd_nurse_log FROM TABLE @zopd_nursing_log_delete.
      ENDIF.

      ENDIF.


        ENDMETHOD.

ENDCLASS.

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
