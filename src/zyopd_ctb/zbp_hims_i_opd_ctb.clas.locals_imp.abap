CLASS lsc_zhims_i_opd_ctb DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_opd_ctb IMPLEMENTATION.

  METHOD save_modified.
    DATA: zopd_ctb               TYPE STANDARD TABLE OF zopd_ctb,
          zopd_ctb_log_create    TYPE STANDARD TABLE OF zopd_ctb_log,
          zopd_ctb_log_update    TYPE STANDARD TABLE OF zopd_ctb_log,
          zopd_ctb_log_delete    TYPE STANDARD TABLE OF zopd_ctb_log,
          ls_zopd_ctb_log_update TYPE zopd_ctb_log.

    DATA: zopd_ctb_slots             TYPE STANDARD TABLE OF zopd_ctb_slots,
          zopd_ctbslot_log_create    TYPE STANDARD TABLE OF zopd_ctbslot_log,
          zopd_ctbslot_log_update    TYPE STANDARD TABLE OF zopd_ctbslot_log,
          ls_zopd_ctbslot_log_update TYPE zopd_ctbslot_log,
          zopd_ctbslot_log_delete    TYPE STANDARD TABLE OF zopd_ctbslot_log.


    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZOPD_CTB'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    IF  create-zhims_i_opd_ctb IS NOT INITIAL.

      zopd_ctb = CORRESPONDING #( create-zhims_i_opd_ctb ).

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

      LOOP AT zopd_ctb ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctb_log_create>).
        GET TIME STAMP FIELD ztime.

        ls_zopd_ctb_log_update-doctorid          = <zhims_i_opd_ctb_log_create>-doctorid.
        ls_zopd_ctb_log_update-zbookdate         = <zhims_i_opd_ctb_log_create>-zbookdate.
        ls_zopd_ctb_log_update-logid             = lv_number.
        ls_zopd_ctb_log_update-zcustid           = <zhims_i_opd_ctb_log_create>-zcustid.
        ls_zopd_ctb_log_update-zpatientid        = <zhims_i_opd_ctb_log_create>-zpatientid.
        ls_zopd_ctb_log_update-zpatientname      = <zhims_i_opd_ctb_log_create>-zpatientname.
        ls_zopd_ctb_log_update-zfname            = <zhims_i_opd_ctb_log_create>-zfname.
        ls_zopd_ctb_log_update-zmname            = <zhims_i_opd_ctb_log_create>-zmname.
        ls_zopd_ctb_log_update-zlname            = <zhims_i_opd_ctb_log_create>-zlname.
        ls_zopd_ctb_log_update-docname           = <zhims_i_opd_ctb_log_create>-docname.
        ls_zopd_ctb_log_update-booking_type      = <zhims_i_opd_ctb_log_create>-booking_type.
        ls_zopd_ctb_log_update-book_cat          = <zhims_i_opd_ctb_log_create>-book_cat.
        ls_zopd_ctb_log_update-week_days         = <zhims_i_opd_ctb_log_create>-week_days.
        ls_zopd_ctb_log_update-spec              = <zhims_i_opd_ctb_log_create>-spec.
        ls_zopd_ctb_log_update-doctype           = <zhims_i_opd_ctb_log_create>-doctype.
        ls_zopd_ctb_log_update-fromtime          = <zhims_i_opd_ctb_log_create>-fromtime.
        ls_zopd_ctb_log_update-totime            = <zhims_i_opd_ctb_log_create>-totime.
        ls_zopd_ctb_log_update-tele_book_id      = <zhims_i_opd_ctb_log_create>-tele_book_id.
        ls_zopd_ctb_log_update-zmob              = <zhims_i_opd_ctb_log_create>-zmob.
        ls_zopd_ctb_log_update-zpayer            = <zhims_i_opd_ctb_log_create>-zpayer.
        ls_zopd_ctb_log_update-zscheduletime     = <zhims_i_opd_ctb_log_create>-zscheduletime.
        ls_zopd_ctb_log_update-zclinictype       = <zhims_i_opd_ctb_log_create>-zclinictype.
        ls_zopd_ctb_log_update-zclinicschedule   = <zhims_i_opd_ctb_log_create>-zclinicschedule.
        ls_zopd_ctb_log_update-zchangedby        = sy-uname.
        ls_zopd_ctb_log_update-changing_operation = 'CREATE'.
        ls_zopd_ctb_log_update-zlcllastchanged   = <zhims_i_opd_ctb_log_create>-zlcllastchanged.
        ls_zopd_ctb_log_update-zlastchanged      = <zhims_i_opd_ctb_log_create>-zlastchanged.
        ls_zopd_ctb_log_update-zchangeat         = ztime.

        APPEND ls_zopd_ctb_log_update TO zopd_ctb_log_create.
      ENDLOOP.
      IF zopd_ctb_log_create IS NOT INITIAL.
        INSERT zopd_ctb_log FROM TABLE @zopd_ctb_log_create.
      ENDIF.

      IF  create-zhims_i_opd_ctb_slots IS NOT INITIAL.
        zopd_ctb_slots = CORRESPONDING #( create-zhims_i_opd_ctb_slots ).
        LOOP AT zopd_ctb_slots ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctbst_log_create>).

          ls_zopd_ctbslot_log_update-doctorid        = <zhims_i_opd_ctbst_log_create>-doctorid.
          ls_zopd_ctbslot_log_update-slno            = <zhims_i_opd_ctbst_log_create>-slno.
          ls_zopd_ctbslot_log_update-bookdate        = <zhims_i_opd_ctbst_log_create>-bookdate.
          ls_zopd_ctbslot_log_update-logid           = lv_number.
          ls_zopd_ctbslot_log_update-slot            = <zhims_i_opd_ctbst_log_create>-slot.
          ls_zopd_ctbslot_log_update-telebookingid   = <zhims_i_opd_ctbst_log_create>-telebookingid.
          ls_zopd_ctbslot_log_update-patientid       = <zhims_i_opd_ctbst_log_create>-patientid.
          ls_zopd_ctbslot_log_update-patient         = <zhims_i_opd_ctbst_log_create>-patient.
          ls_zopd_ctbslot_log_update-gender          = <zhims_i_opd_ctbst_log_create>-gender.
          ls_zopd_ctbslot_log_update-payername       = <zhims_i_opd_ctbst_log_create>-payername.
          ls_zopd_ctbslot_log_update-payeruhid       = <zhims_i_opd_ctbst_log_create>-payeruhid.
          ls_zopd_ctbslot_log_update-payercat        = <zhims_i_opd_ctbst_log_create>-payercat.
          ls_zopd_ctbslot_log_update-mob             = <zhims_i_opd_ctbst_log_create>-mob.
          ls_zopd_ctbslot_log_update-changing_operation = 'CREATE'.
          ls_zopd_ctbslot_log_update-zchangedby      = sy-uname.
          ls_zopd_ctbslot_log_update-zchangeat       = ztime.

          APPEND ls_zopd_ctbslot_log_update TO zopd_ctbslot_log_create.
        ENDLOOP.
        IF zopd_ctbslot_log_create IS NOT INITIAL.
          INSERT zopd_ctbslot_log FROM TABLE @zopd_ctbslot_log_create.
        ENDIF.
      ENDIF.

    ENDIF.


    IF  update-zhims_i_opd_ctb IS NOT INITIAL.

      zopd_ctb = CORRESPONDING #( update-zhims_i_opd_ctb ).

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

      LOOP AT zopd_ctb ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctb_log_update>).

        GET TIME STAMP FIELD ztime.

        ls_zopd_ctb_log_update-doctorid          = <zhims_i_opd_ctb_log_update>-doctorid.
        ls_zopd_ctb_log_update-zbookdate         = <zhims_i_opd_ctb_log_update>-zbookdate.
        ls_zopd_ctb_log_update-logid             = lv_number.
        ls_zopd_ctb_log_update-zcustid           = <zhims_i_opd_ctb_log_update>-zcustid.
        ls_zopd_ctb_log_update-zpatientid        = <zhims_i_opd_ctb_log_update>-zpatientid.
        ls_zopd_ctb_log_update-zpatientname      = <zhims_i_opd_ctb_log_update>-zpatientname.
        ls_zopd_ctb_log_update-zfname            = <zhims_i_opd_ctb_log_update>-zfname.
        ls_zopd_ctb_log_update-zmname            = <zhims_i_opd_ctb_log_update>-zmname.
        ls_zopd_ctb_log_update-zlname            = <zhims_i_opd_ctb_log_update>-zlname.
        ls_zopd_ctb_log_update-docname           = <zhims_i_opd_ctb_log_update>-docname.
        ls_zopd_ctb_log_update-booking_type      = <zhims_i_opd_ctb_log_update>-booking_type.
        ls_zopd_ctb_log_update-book_cat          = <zhims_i_opd_ctb_log_update>-book_cat.
        ls_zopd_ctb_log_update-week_days         = <zhims_i_opd_ctb_log_update>-week_days.
        ls_zopd_ctb_log_update-spec              = <zhims_i_opd_ctb_log_update>-spec.
        ls_zopd_ctb_log_update-doctype           = <zhims_i_opd_ctb_log_update>-doctype.
        ls_zopd_ctb_log_update-fromtime          = <zhims_i_opd_ctb_log_update>-fromtime.
        ls_zopd_ctb_log_update-totime            = <zhims_i_opd_ctb_log_update>-totime.
        ls_zopd_ctb_log_update-tele_book_id      = <zhims_i_opd_ctb_log_update>-tele_book_id.
        ls_zopd_ctb_log_update-zmob              = <zhims_i_opd_ctb_log_update>-zmob.
        ls_zopd_ctb_log_update-zpayer            = <zhims_i_opd_ctb_log_update>-zpayer.
        ls_zopd_ctb_log_update-zscheduletime     = <zhims_i_opd_ctb_log_update>-zscheduletime.
        ls_zopd_ctb_log_update-zclinictype       = <zhims_i_opd_ctb_log_update>-zclinictype.
        ls_zopd_ctb_log_update-zclinicschedule   = <zhims_i_opd_ctb_log_update>-zclinicschedule.
        ls_zopd_ctb_log_update-zchangedby        = sy-uname.
        ls_zopd_ctb_log_update-changing_operation = 'UPDATE'.
        ls_zopd_ctb_log_update-zlcllastchanged   = <zhims_i_opd_ctb_log_update>-zlcllastchanged.
        ls_zopd_ctb_log_update-zlastchanged      = <zhims_i_opd_ctb_log_update>-zlastchanged.
        ls_zopd_ctb_log_update-zchangeat         = ztime.

        APPEND ls_zopd_ctb_log_update TO zopd_ctb_log_update.
      ENDLOOP.
      IF zopd_ctb_log_update IS NOT INITIAL.
        INSERT zopd_ctb_log FROM TABLE @zopd_ctb_log_update.
      ENDIF.
*********************************************

      IF  create-zhims_i_opd_ctb_slots IS NOT INITIAL.
        zopd_ctb_slots = CORRESPONDING #( create-zhims_i_opd_ctb_slots ).
        LOOP AT zopd_ctb_slots ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctbstclog_create>).

          ls_zopd_ctbslot_log_update-doctorid        = <zhims_i_opd_ctbstclog_create>-doctorid.
          ls_zopd_ctbslot_log_update-slno            = <zhims_i_opd_ctbstclog_create>-slno.
          ls_zopd_ctbslot_log_update-bookdate        = <zhims_i_opd_ctbstclog_create>-bookdate.
          ls_zopd_ctbslot_log_update-logid           = lv_number.
          ls_zopd_ctbslot_log_update-slot            = <zhims_i_opd_ctbstclog_create>-slot.
          ls_zopd_ctbslot_log_update-telebookingid   = <zhims_i_opd_ctbstclog_create>-telebookingid.
          ls_zopd_ctbslot_log_update-patientid       = <zhims_i_opd_ctbstclog_create>-patientid.
          ls_zopd_ctbslot_log_update-patient         = <zhims_i_opd_ctbstclog_create>-patient.
          ls_zopd_ctbslot_log_update-gender          = <zhims_i_opd_ctbstclog_create>-gender.
          ls_zopd_ctbslot_log_update-payername       = <zhims_i_opd_ctbstclog_create>-payername.
          ls_zopd_ctbslot_log_update-payeruhid       = <zhims_i_opd_ctbstclog_create>-payeruhid.
          ls_zopd_ctbslot_log_update-payercat        = <zhims_i_opd_ctbstclog_create>-payercat.
          ls_zopd_ctbslot_log_update-mob             = <zhims_i_opd_ctbstclog_create>-mob.
          ls_zopd_ctbslot_log_update-changing_operation = 'CREATE'.
          ls_zopd_ctbslot_log_update-zchangedby      = sy-uname.
          ls_zopd_ctbslot_log_update-zchangeat       = ztime.

          APPEND ls_zopd_ctbslot_log_update TO zopd_ctbslot_log_create.
        ENDLOOP.
        IF zopd_ctbslot_log_create IS NOT INITIAL.
          INSERT zopd_ctbslot_log FROM TABLE @zopd_ctbslot_log_create.
        ENDIF.

      ELSEIF  update-zhims_i_opd_ctb_slots IS NOT INITIAL.
        zopd_ctb_slots = CORRESPONDING #( update-zhims_i_opd_ctb_slots ).
        LOOP AT zopd_ctb_slots ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctbst_log_update>).

          ls_zopd_ctbslot_log_update-doctorid        = <zhims_i_opd_ctbst_log_update>-doctorid.
          ls_zopd_ctbslot_log_update-slno            = <zhims_i_opd_ctbst_log_update>-slno.
          ls_zopd_ctbslot_log_update-bookdate        = <zhims_i_opd_ctbst_log_update>-bookdate.
          ls_zopd_ctbslot_log_update-logid           = lv_number.
          ls_zopd_ctbslot_log_update-slot            = <zhims_i_opd_ctbst_log_update>-slot.
          ls_zopd_ctbslot_log_update-telebookingid   = <zhims_i_opd_ctbst_log_update>-telebookingid.
          ls_zopd_ctbslot_log_update-patientid       = <zhims_i_opd_ctbst_log_update>-patientid.
          ls_zopd_ctbslot_log_update-patient         = <zhims_i_opd_ctbst_log_update>-patient.
          ls_zopd_ctbslot_log_update-gender          = <zhims_i_opd_ctbst_log_update>-gender.
          ls_zopd_ctbslot_log_update-payername       = <zhims_i_opd_ctbst_log_update>-payername.
          ls_zopd_ctbslot_log_update-payeruhid       = <zhims_i_opd_ctbst_log_update>-payeruhid.
          ls_zopd_ctbslot_log_update-payercat        = <zhims_i_opd_ctbst_log_update>-payercat.
          ls_zopd_ctbslot_log_update-mob             = <zhims_i_opd_ctbst_log_update>-mob.
          ls_zopd_ctbslot_log_update-changing_operation = 'UPDATE'.
          ls_zopd_ctbslot_log_update-zchangedby      = sy-uname.
          ls_zopd_ctbslot_log_update-zchangeat       = ztime.

          APPEND ls_zopd_ctbslot_log_update TO zopd_ctbslot_log_update.
        ENDLOOP.
        IF zopd_ctbslot_log_update IS NOT INITIAL.
          INSERT zopd_ctbslot_log FROM TABLE @zopd_ctbslot_log_update.
        ENDIF.

      ELSEIF  delete-zhims_i_opd_ctb_slots IS NOT INITIAL.
        CLEAR: ls_zopd_ctbslot_log_update.
        zopd_ctb_slots = CORRESPONDING #( delete-zhims_i_opd_ctb_slots ).
        LOOP AT zopd_ctb_slots ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctbst_log_delete>).
          ls_zopd_ctbslot_log_update-doctorid        = <zhims_i_opd_ctbst_log_delete>-doctorid.
          ls_zopd_ctbslot_log_update-slno            = <zhims_i_opd_ctbst_log_delete>-slno.
          ls_zopd_ctbslot_log_update-bookdate        = <zhims_i_opd_ctbst_log_delete>-bookdate.
          ls_zopd_ctbslot_log_update-logid           = lv_number.
          ls_zopd_ctbslot_log_update-slot            = <zhims_i_opd_ctbst_log_delete>-slot.
          ls_zopd_ctbslot_log_update-telebookingid   = <zhims_i_opd_ctbst_log_delete>-telebookingid.
          ls_zopd_ctbslot_log_update-patientid       = <zhims_i_opd_ctbst_log_delete>-patientid.
          ls_zopd_ctbslot_log_update-patient         = <zhims_i_opd_ctbst_log_delete>-patient.
          ls_zopd_ctbslot_log_update-gender          = <zhims_i_opd_ctbst_log_delete>-gender.
          ls_zopd_ctbslot_log_update-payername       = <zhims_i_opd_ctbst_log_delete>-payername.
          ls_zopd_ctbslot_log_update-payeruhid       = <zhims_i_opd_ctbst_log_delete>-payeruhid.
          ls_zopd_ctbslot_log_update-payercat        = <zhims_i_opd_ctbst_log_delete>-payercat.
          ls_zopd_ctbslot_log_update-mob             = <zhims_i_opd_ctbst_log_delete>-mob.
          ls_zopd_ctbslot_log_update-changing_operation = 'DELETE'.
          ls_zopd_ctbslot_log_update-zchangedby      = sy-uname.
          ls_zopd_ctbslot_log_update-zchangeat       = ztime.

          APPEND ls_zopd_ctbslot_log_update TO zopd_ctbslot_log_delete.
        ENDLOOP.
        IF zopd_ctbslot_log_delete IS NOT INITIAL.
          INSERT zopd_ctbslot_log FROM TABLE @zopd_ctbslot_log_delete.
        ENDIF.
      ENDIF.


    ENDIF.

    IF  delete-zhims_i_opd_ctb IS NOT INITIAL.
      CLEAR: ls_zopd_ctb_log_update.
      zopd_ctb = CORRESPONDING #( delete-zhims_i_opd_ctb ).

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

      LOOP AT zopd_ctb ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctb_log_delete>).
        GET TIME STAMP FIELD ztime.

*        IF <zhims_i_opd_ctb_log_delete>-doctorid = if_abap_behv=>mk-on.

        ls_zopd_ctb_log_update-doctorid          = <zhims_i_opd_ctb_log_delete>-doctorid.
        ls_zopd_ctb_log_update-zbookdate         = <zhims_i_opd_ctb_log_delete>-zbookdate.
        ls_zopd_ctb_log_update-logid             = lv_number.
        ls_zopd_ctb_log_update-zcustid           = <zhims_i_opd_ctb_log_delete>-zcustid.
        ls_zopd_ctb_log_update-zpatientid        = <zhims_i_opd_ctb_log_delete>-zpatientid.
        ls_zopd_ctb_log_update-zpatientname      = <zhims_i_opd_ctb_log_delete>-zpatientname.
        ls_zopd_ctb_log_update-zfname            = <zhims_i_opd_ctb_log_delete>-zfname.
        ls_zopd_ctb_log_update-zmname            = <zhims_i_opd_ctb_log_delete>-zmname.
        ls_zopd_ctb_log_update-zlname            = <zhims_i_opd_ctb_log_delete>-zlname.
        ls_zopd_ctb_log_update-docname           = <zhims_i_opd_ctb_log_delete>-docname.
        ls_zopd_ctb_log_update-booking_type      = <zhims_i_opd_ctb_log_delete>-booking_type.
        ls_zopd_ctb_log_update-book_cat          = <zhims_i_opd_ctb_log_delete>-book_cat.
        ls_zopd_ctb_log_update-week_days         = <zhims_i_opd_ctb_log_delete>-week_days.
        ls_zopd_ctb_log_update-spec              = <zhims_i_opd_ctb_log_delete>-spec.
        ls_zopd_ctb_log_update-doctype           = <zhims_i_opd_ctb_log_delete>-doctype.
        ls_zopd_ctb_log_update-fromtime          = <zhims_i_opd_ctb_log_delete>-fromtime.
        ls_zopd_ctb_log_update-totime            = <zhims_i_opd_ctb_log_delete>-totime.
        ls_zopd_ctb_log_update-tele_book_id      = <zhims_i_opd_ctb_log_delete>-tele_book_id.
        ls_zopd_ctb_log_update-zmob              = <zhims_i_opd_ctb_log_delete>-zmob.
        ls_zopd_ctb_log_update-zpayer            = <zhims_i_opd_ctb_log_delete>-zpayer.
        ls_zopd_ctb_log_update-zscheduletime     = <zhims_i_opd_ctb_log_delete>-zscheduletime.
        ls_zopd_ctb_log_update-zclinictype       = <zhims_i_opd_ctb_log_delete>-zclinictype.
        ls_zopd_ctb_log_update-zclinicschedule   = <zhims_i_opd_ctb_log_delete>-zclinicschedule.
        ls_zopd_ctb_log_update-zchangedby         = sy-uname.
        ls_zopd_ctb_log_update-changing_operation = 'DELETE'.
*        ls_zopd_ctb_log_update-zlcllastchanged    = <zhims_i_opd_ctb_log_update>-zlcllastchanged.
*        ls_zopd_ctb_log_update-zlastchanged      = <zhims_i_opd_ctb_log_update>-zlastchanged.
        ls_zopd_ctb_log_update-zchangeat         = ztime.

        APPEND ls_zopd_ctb_log_update TO zopd_ctb_log_delete.
      ENDLOOP.
      IF zopd_ctb_log_delete IS NOT INITIAL.
        INSERT zopd_ctb_log FROM TABLE @zopd_ctb_log_delete.
      ENDIF.

      IF  delete-zhims_i_opd_ctb_slots IS NOT INITIAL.
        CLEAR: ls_zopd_ctbslot_log_update,zopd_ctbslot_log_delete.
        zopd_ctb_slots = CORRESPONDING #( delete-zhims_i_opd_ctb_slots ).
        LOOP AT zopd_ctb_slots ASSIGNING FIELD-SYMBOL(<zhims_i_opd_ctbstdlog_delete>).
          ls_zopd_ctbslot_log_update-doctorid        = <zhims_i_opd_ctbstdlog_delete>-doctorid.
          ls_zopd_ctbslot_log_update-slno            = <zhims_i_opd_ctbstdlog_delete>-slno.
          ls_zopd_ctbslot_log_update-bookdate        = <zhims_i_opd_ctbstdlog_delete>-bookdate.
          ls_zopd_ctbslot_log_update-logid           = lv_number.
          ls_zopd_ctbslot_log_update-slot            = <zhims_i_opd_ctbstdlog_delete>-slot.
          ls_zopd_ctbslot_log_update-telebookingid   = <zhims_i_opd_ctbstdlog_delete>-telebookingid.
          ls_zopd_ctbslot_log_update-patientid       = <zhims_i_opd_ctbstdlog_delete>-patientid.
          ls_zopd_ctbslot_log_update-patient         = <zhims_i_opd_ctbstdlog_delete>-patient.
          ls_zopd_ctbslot_log_update-gender          = <zhims_i_opd_ctbstdlog_delete>-gender.
          ls_zopd_ctbslot_log_update-payername       = <zhims_i_opd_ctbstdlog_delete>-payername.
          ls_zopd_ctbslot_log_update-payeruhid       = <zhims_i_opd_ctbstdlog_delete>-payeruhid.
          ls_zopd_ctbslot_log_update-payercat        = <zhims_i_opd_ctbstdlog_delete>-payercat.
          ls_zopd_ctbslot_log_update-mob             = <zhims_i_opd_ctbstdlog_delete>-mob.
          ls_zopd_ctbslot_log_update-changing_operation = 'DELETE'.
          ls_zopd_ctbslot_log_update-zchangedby      = sy-uname.
          ls_zopd_ctbslot_log_update-zchangeat       = ztime.

          APPEND ls_zopd_ctbslot_log_update TO zopd_ctbslot_log_delete.
        ENDLOOP.
        IF zopd_ctbslot_log_delete IS NOT INITIAL.
          INSERT zopd_ctbslot_log FROM TABLE @zopd_ctbslot_log_delete.
        ENDIF.
      ENDIF.

    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_ctb_slots DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    CONSTANTS : c_min  TYPE i VALUE 1000000,
                c_max  TYPE i VALUE 1999999,
                c_code TYPE char03 VALUE 'CTB'.
    METHODS telebookingid FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_ctb_slots~telebookingid.
    METHODS patname FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_ctb_slots~patname.

ENDCLASS.

CLASS lhc_zhims_i_opd_ctb_slots IMPLEMENTATION.

  METHOD telebookingid.
*    READ ENTITIES OF zhims_i_opd_ctb IN LOCAL MODE
*    ENTITY zhims_i_opd_ctb BY \_child ALL FIELDS WITH
*    CORRESPONDING #( keys ) RESULT DATA(lt_child).
*    LOOP AT lt_child INTO DATA(ls_child).
*      SELECT MAX( telebookingid ) FROM zopd_ctb_slots INTO @DATA(tb_id).
*      SELECT MAX( telebookingid ) FROM zopd_ctb_slot_dt INTO @DATA(tb_id_dt).
*      DATA(id_max) = CONV i( tb_id+3(7) ).
*      DATA(id_max1) = CONV i( tb_id_dt+3(7) ).
*
*
*      IF id_max IS INITIAL OR id_max LT c_min.
**        id_max = c_min.
*        IF id_max1 IS NOT INITIAL AND id_max1 GE id_max.
*          id_max = id_max1.
*          id_max += 1.
*        ELSE.
*          id_max = c_min.
*        ENDIF.
*      ELSE.
*        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
*          id_max = id_max1.
*          id_max += 1.
*        ELSE.
*          id_max += 1.
*        ENDIF.
*      ENDIF.
*      DATA(new_id) = |{ c_code }|  && |{ id_max }| .
*
*
*      MODIFY ENTITY IN LOCAL MODE
*       zhims_i_opd_ctb_slots
*
*             UPDATE FIELDS ( telebookingid )
*             WITH VALUE #( (
*                             %tky = ls_child-%tky
*
*                             telebookingid = new_id
*                         %control = VALUE #(
*                             telebookingid    = if_abap_behv=>mk-on
*
*                       ) ) ) .
*
*    ENDLOOP.

  ENDMETHOD.

  METHOD patname.
    READ ENTITIES OF zhims_i_opd_ctb IN LOCAL MODE
    ENTITY  zhims_i_opd_ctb_slots
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_slots).
    LOOP AT it_slots INTO DATA(slots).


      SELECT SINGLE concatenated_name  FROM zhims_i_patient_reg
      WHERE customerid = @slots-patientid
      INTO @DATA(lv_patname).
      SELECT SINGLE zmob  FROM zhims_i_patient_reg
      WHERE customerid = @slots-patientid
      INTO @DATA(lv_MOB).

      IF lv_patname IS INITIAL.
        lv_patname = |Booked. Bill no { slots-patientid }|.
      ENDIF.
*if slots-Patient is not initial.

      MODIFY ENTITY IN LOCAL MODE zhims_i_opd_ctb_slots
         UPDATE FIELDS (  patient Mob )
         WITH VALUE #( ( %key = slots-%key
                         %is_draft = slots-%is_draft
                         patient = lv_patname
                         Mob = lv_mob
                     %control = VALUE #(
                    patient    = if_abap_behv=>mk-on
                    mob = if_abap_behv=>mk-on

                   ) ) ) .
*ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_ctb DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_opd_ctb RESULT result.
    METHODS weekdayscal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_ctb~weekdayscal.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_opd_ctb RESULT result.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_ctb\_child.
*    METHODS earlynumbering_create FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_opd_ctb.

ENDCLASS.

CLASS lhc_zhims_i_opd_ctb IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

*  METHOD earlynumbering_create.

*    SELECT SINGLE FROM zopd_ctb FIELDS MAX( ztelebookingid )  INTO @DATA(id_max).
*     SELECT SINGLE FROM zopd_ctb_dt FIELDS MAX( ztelebookingid )  INTO @DATA(id_max1).
**    select single from zpatient_reg fields (  ) into @data(ls_patient)
*    LOOP AT entities INTO DATA(entity).
*        IF id_max1 IS NOT INITIAL AND id_max1 GE id_max.
*          id_max = id_max1.
**          id_max += 1.
*        ELSE.
*          id_max += 1.
*        ENDIF.
*
*      entity-Ztelebookingid = id_max.
*      DATA l_cust TYPE c LENGTH 12.
**      ASSIGN entity-Ztelebookingid to  casting.
*      entity-Zcustid = |{ entity-Ztelebookingid ALPHA = OUT }|.
*
*
*
*      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_opd_ctb.

*    ENDLOOP.
*  ENDMETHOD.

  METHOD weekdayscal.
*    DATA: lv_date        TYPE sydate,
*          lv_weekday_num TYPE i,
*          lt_weekdays    TYPE TABLE OF char9 WITH EMPTY KEY.
*
*
*    lt_weekdays = VALUE #( ( 'MONDAY' ) ( 'TUESDAY' ) ( 'WEDNESDAY' )
*                           ( 'THURSDAY' ) ( 'FRIDAY' ) ( 'SATURDAY' )
*                           ( 'SUNDAY' ) ).
*
*    READ ENTITIES OF zhims_i_opd_ctb IN LOCAL MODE
*       ENTITY  zhims_i_opd_ctb
*       ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).
*    LOOP AT it_clinic INTO DATA(ls_item).
*      lv_date = ls_item-Zbookdate.
*      lv_weekday_num = ( lv_date ) MOD 7 - 1.
*      IF lt_weekdays IS NOT INITIAL.
*        DATA(ev_weekday_name) = lt_weekdays[ lv_weekday_num ].
*
*        MODIFY ENTITY IN LOCAL MODE zhims_i_opd_ctb
*             UPDATE FIELDS ( week_days )
*             WITH VALUE #( (
*                             %tky = ls_item-%tky
*                             %is_draft = ls_item-%is_draft
*                             week_days = ev_weekday_name
*                         %control = VALUE #(
*                             week_days    = if_abap_behv=>mk-on
*
*                       ) ) ) .
*      ENDIF.
*
*
*
*    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT slno AS slno, doctorid AS doctorid FROM zopd_ctb_slot_dt
  FOR ALL ENTRIES IN @entities
  WHERE doctorid = @entities-doctorid
  INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE doctorid = @ls_final_key-doctorid
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-slno = lv_itemno.
        ls_item-doctorid = ls_final_key-doctorid.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key )
                        TO mapped-zhims_i_opd_ctb_slots.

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
    WHERE appname = 'OPDCTB'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
*    IF requested_authorizations-%create = if_abap_behv=>mk-on.
*      IF ls_auth-createflag = abap_true.
*        result-%create =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%create =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
    IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
*    IF  requested_authorizations-%action-Post = if_abap_behv=>mk-on.
*      IF ls_auth-readflag = abap_true.
*        result-%action-post =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%action-post =  if_abap_behv=>auth-unauthorized .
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

ENDCLASS.
