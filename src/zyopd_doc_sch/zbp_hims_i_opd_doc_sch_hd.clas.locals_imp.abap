CLASS lsc_zhims_i_opd_doc_sch_hd DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_opd_doc_sch_hd IMPLEMENTATION.

  METHOD save_modified.
    DATA: zopd_doc_sche              TYPE STANDARD TABLE OF zopd_doc_sche,
          zopd_doc_sch_log_create    TYPE STANDARD TABLE OF zopd_doc_sch_log,
          zopd_doc_sch_log_update    TYPE STANDARD TABLE OF zopd_doc_sch_log,
          zopd_doc_sch_log_delete    TYPE STANDARD TABLE OF zopd_doc_sch_log,
          ls_zopd_doc_sch_log_update TYPE zopd_doc_sch_log.

    DATA: zopd_doc_sche_i            TYPE STANDARD TABLE OF zopd_doc_sche_i,
          zopddocsch_i_log_create    TYPE STANDARD TABLE OF zopddocsch_i_log,
          zopddocsch_i_log_update    TYPE STANDARD TABLE OF zopddocsch_i_log,
          ls_zopddocsch_i_log_update TYPE zopddocsch_i_log,
          zopddocsch_i_log_delete    TYPE STANDARD TABLE OF zopddocsch_i_log.

    DATA: zdoc_sch_leave             TYPE STANDARD TABLE OF zdoc_sch_leave,
          zdoc_sch_lev_log_create    TYPE STANDARD TABLE OF zdoc_sch_lev_log,
          zdoc_sch_lev_log_update    TYPE STANDARD TABLE OF zdoc_sch_lev_log,
          ls_zdoc_sch_lev_log_update TYPE zdoc_sch_lev_log,
          zdoc_sch_lev_log_delete    TYPE STANDARD TABLE OF zdoc_sch_lev_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZDOC_SCH'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.
*          ***************CREATE***************************
    IF  create-zhims_i_opd_doc_sch_hd IS NOT INITIAL.
      zopd_doc_sche = CORRESPONDING #( create-zhims_i_opd_doc_sch_hd ).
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
      LOOP AT zopd_doc_sche ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_create>).
        GET TIME STAMP FIELD ztime.
        ls_zopd_doc_sch_log_update-logid             = lv_number.
        ls_zopd_doc_sch_log_update-dept              = <zhims_i_opd_doc_log_create>-dept.
        ls_zopd_doc_sch_log_update-docname           = <zhims_i_opd_doc_log_create>-docname.
        ls_zopd_doc_sch_log_update-docid             = <zhims_i_opd_doc_log_create>-docid.
        ls_zopd_doc_sch_log_update-zcreatedby        = <zhims_i_opd_doc_log_create>-zcreatedby.
        ls_zopd_doc_sch_log_update-zcreatedat        = <zhims_i_opd_doc_log_create>-zcreatedat.
        ls_zopd_doc_sch_log_update-zchngdby          = <zhims_i_opd_doc_log_create>-zchngdby.
        ls_zopd_doc_sch_log_update-zchangedby        = sy-uname.
        ls_zopd_doc_sch_log_update-zchangeat         = ztime.
        ls_zopd_doc_sch_log_update-changing_operation = 'CREATE'.
        ls_zopd_doc_sch_log_update-zlcllastchanged = <zhims_i_opd_doc_log_create>-zlcllastchanged.
        ls_zopd_doc_sch_log_update-zlastchanged = <zhims_i_opd_doc_log_create>-zlastchanged.
        APPEND ls_zopd_doc_sch_log_update TO zopd_doc_sch_log_create.
      ENDLOOP.
      IF zopd_doc_sch_log_create IS NOT INITIAL.
        INSERT zopd_doc_sch_log FROM TABLE @zopd_doc_sch_log_create.
      ENDIF.

      IF  create-zhims_i_opd_doc_sch_item IS NOT INITIAL.
        zopd_doc_sche_i = CORRESPONDING #( create-zhims_i_opd_doc_sch_item ).
        LOOP AT zopd_doc_sche_i ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_i_create>).
          ls_zopddocsch_i_log_update-logid              = lv_number.
          ls_zopddocsch_i_log_update-dept               = <zhims_i_opd_doc_log_i_create>-dept.
          ls_zopddocsch_i_log_update-docname            = <zhims_i_opd_doc_log_i_create>-docname.
          ls_zopddocsch_i_log_update-slno               = <zhims_i_opd_doc_log_i_create>-slno.
          ls_zopddocsch_i_log_update-selectday          = <zhims_i_opd_doc_log_i_create>-selectday.
          ls_zopddocsch_i_log_update-room               = <zhims_i_opd_doc_log_i_create>-room.
          ls_zopddocsch_i_log_update-chamber            = <zhims_i_opd_doc_log_i_create>-chamber.
          ls_zopddocsch_i_log_update-shift              = <zhims_i_opd_doc_log_i_create>-shift.
          ls_zopddocsch_i_log_update-ftime              = <zhims_i_opd_doc_log_i_create>-ftime.
          ls_zopddocsch_i_log_update-totime             = <zhims_i_opd_doc_log_i_create>-totime.
          ls_zopddocsch_i_log_update-intervals          = <zhims_i_opd_doc_log_i_create>-intervals.
          ls_zopddocsch_i_log_update-nopat              = <zhims_i_opd_doc_log_i_create>-nopat.
          ls_zopddocsch_i_log_update-availability       = <zhims_i_opd_doc_log_i_create>-availability.
          ls_zopddocsch_i_log_update-zcreatedby         = <zhims_i_opd_doc_log_i_create>-zcreatedby.
          ls_zopddocsch_i_log_update-zcreatedat         = <zhims_i_opd_doc_log_i_create>-zcreatedat.
          ls_zopddocsch_i_log_update-zchangedby         = sy-uname.
          ls_zopddocsch_i_log_update-zchangeat          = ztime.
          ls_zopddocsch_i_log_update-changing_operation = 'CREATE'.
          ls_zopddocsch_i_log_update-zchngdby           = <zhims_i_opd_doc_log_i_create>-zchngdby.
          ls_zopddocsch_i_log_update-zlcllastchanged    = <zhims_i_opd_doc_log_i_create>-zlcllastchanged.
          ls_zopddocsch_i_log_update-zlastchanged       = <zhims_i_opd_doc_log_i_create>-zlastchanged.
          APPEND ls_zopddocsch_i_log_update TO zopddocsch_i_log_create.
        ENDLOOP.

        IF zopddocsch_i_log_create IS NOT INITIAL.
          INSERT zopddocsch_i_log FROM TABLE @zopddocsch_i_log_create.
        ENDIF.

      ENDIF.

      IF  create-zhims_i_opd_doc_leave IS NOT INITIAL.
        zdoc_sch_leave = CORRESPONDING #( create-zhims_i_opd_doc_leave ).
        LOOP AT zdoc_sch_leave ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_l_create>).
          ls_zdoc_sch_lev_log_update-logid                = lv_number.
          ls_zdoc_sch_lev_log_update-dept                 = <zhims_i_opd_doc_log_l_create>-dept.
          ls_zdoc_sch_lev_log_update-docname              = <zhims_i_opd_doc_log_l_create>-docname.
          ls_zdoc_sch_lev_log_update-slno                 = <zhims_i_opd_doc_log_l_create>-slno.
          ls_zdoc_sch_lev_log_update-fromdt               = <zhims_i_opd_doc_log_l_create>-fromdt.
          ls_zdoc_sch_lev_log_update-todt                 = <zhims_i_opd_doc_log_l_create>-todt.
          ls_zdoc_sch_lev_log_update-remarks              = <zhims_i_opd_doc_log_l_create>-remarks.
          ls_zdoc_sch_lev_log_update-zchangedby           = sy-uname.
          ls_zdoc_sch_lev_log_update-zchangeat            = ztime.
          ls_zdoc_sch_lev_log_update-changing_operation   = 'CREATE'.
          APPEND ls_zdoc_sch_lev_log_update TO zdoc_sch_lev_log_create.
        ENDLOOP.
        IF zdoc_sch_lev_log_create IS NOT INITIAL.
          INSERT zdoc_sch_lev_log FROM TABLE @zdoc_sch_lev_log_create.
        ENDIF.
      ENDIF.
    ENDIF.


*              **************UPDATE***************************

    IF  update-zhims_i_opd_doc_sch_hd IS NOT INITIAL.

      zopd_doc_sche = CORRESPONDING #( update-zhims_i_opd_doc_sch_hd ).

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


      LOOP AT zopd_doc_sche ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_update>).
        GET TIME STAMP FIELD ztime.
        ls_zopd_doc_sch_log_update-logid             = lv_number.
        ls_zopd_doc_sch_log_update-dept              = <zhims_i_opd_doc_log_update>-dept.
        ls_zopd_doc_sch_log_update-docname           = <zhims_i_opd_doc_log_update>-docname.
        ls_zopd_doc_sch_log_update-docid             = <zhims_i_opd_doc_log_update>-docid.
        ls_zopd_doc_sch_log_update-zcreatedby        = <zhims_i_opd_doc_log_update>-zcreatedby.
        ls_zopd_doc_sch_log_update-zcreatedat        = <zhims_i_opd_doc_log_update>-zcreatedat.
        ls_zopd_doc_sch_log_update-zchngdby          = <zhims_i_opd_doc_log_update>-zchngdby.
        ls_zopd_doc_sch_log_update-zchangedby        = sy-uname.
        ls_zopd_doc_sch_log_update-zchangeat         = ztime.
        ls_zopd_doc_sch_log_update-changing_operation = 'UPDATE'.
        ls_zopd_doc_sch_log_update-zlcllastchanged = <zhims_i_opd_doc_log_update>-zlcllastchanged.
        ls_zopd_doc_sch_log_update-zlastchanged = <zhims_i_opd_doc_log_update>-zlastchanged.
        APPEND ls_zopd_doc_sch_log_update TO zopd_doc_sch_log_update.
      ENDLOOP.
      IF zopd_doc_sch_log_update IS NOT INITIAL.
        INSERT zopd_doc_sch_log FROM TABLE @zopd_doc_sch_log_update.
      ENDIF.



      IF  create-zhims_i_opd_doc_sch_item IS NOT INITIAL.
        zopd_doc_sche_i = CORRESPONDING #( create-zhims_i_opd_doc_sch_item ).
        LOOP AT zopd_doc_sche_i ASSIGNING FIELD-SYMBOL(<zhims_i_opddoc_log_ic_create>).
          ls_zopddocsch_i_log_update-logid              = lv_number.
          ls_zopddocsch_i_log_update-dept               = <zhims_i_opddoc_log_ic_create>-dept.
          ls_zopddocsch_i_log_update-docname            = <zhims_i_opddoc_log_ic_create>-docname.
          ls_zopddocsch_i_log_update-slno               = <zhims_i_opddoc_log_ic_create>-slno.
          ls_zopddocsch_i_log_update-selectday          = <zhims_i_opddoc_log_ic_create>-selectday.
          ls_zopddocsch_i_log_update-room               = <zhims_i_opddoc_log_ic_create>-room.
          ls_zopddocsch_i_log_update-chamber            = <zhims_i_opddoc_log_ic_create>-chamber.
          ls_zopddocsch_i_log_update-shift              = <zhims_i_opddoc_log_ic_create>-shift.
          ls_zopddocsch_i_log_update-ftime              = <zhims_i_opddoc_log_ic_create>-ftime.
          ls_zopddocsch_i_log_update-totime             = <zhims_i_opddoc_log_ic_create>-totime.
          ls_zopddocsch_i_log_update-intervals          = <zhims_i_opddoc_log_ic_create>-intervals.
          ls_zopddocsch_i_log_update-nopat              = <zhims_i_opddoc_log_ic_create>-nopat.
          ls_zopddocsch_i_log_update-availability       = <zhims_i_opddoc_log_ic_create>-availability.
          ls_zopddocsch_i_log_update-zcreatedby         = <zhims_i_opddoc_log_ic_create>-zcreatedby.
          ls_zopddocsch_i_log_update-zcreatedat         = <zhims_i_opddoc_log_ic_create>-zcreatedat.
          ls_zopddocsch_i_log_update-zchangedby         = sy-uname.
          ls_zopddocsch_i_log_update-zchangeat          = ztime.
          ls_zopddocsch_i_log_update-changing_operation = 'CREATE'.
          ls_zopddocsch_i_log_update-zchngdby           = <zhims_i_opddoc_log_ic_create>-zchngdby.
          ls_zopddocsch_i_log_update-zlcllastchanged    = <zhims_i_opddoc_log_ic_create>-zlcllastchanged.
          ls_zopddocsch_i_log_update-zlastchanged       = <zhims_i_opddoc_log_ic_create>-zlastchanged.
          APPEND ls_zopddocsch_i_log_update TO zopddocsch_i_log_create.
        ENDLOOP.
        IF zopddocsch_i_log_create IS NOT INITIAL.
          INSERT zopddocsch_i_log FROM TABLE @zopddocsch_i_log_create.
        ENDIF.

      ELSEIF  update-zhims_i_opd_doc_sch_item IS NOT INITIAL.
        zopd_doc_sche_i = CORRESPONDING #( update-zhims_i_opd_doc_sch_item ).
        LOOP AT zopd_doc_sche_i ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_i_update>).
          ls_zopddocsch_i_log_update-logid              = lv_number.
          ls_zopddocsch_i_log_update-dept               = <zhims_i_opd_doc_log_i_update>-dept.
          ls_zopddocsch_i_log_update-docname            = <zhims_i_opd_doc_log_i_update>-docname.
          ls_zopddocsch_i_log_update-slno               = <zhims_i_opd_doc_log_i_update>-slno.
          ls_zopddocsch_i_log_update-selectday          = <zhims_i_opd_doc_log_i_update>-selectday.
          ls_zopddocsch_i_log_update-room               = <zhims_i_opd_doc_log_i_update>-room.
          ls_zopddocsch_i_log_update-chamber            = <zhims_i_opd_doc_log_i_update>-chamber.
          ls_zopddocsch_i_log_update-shift              = <zhims_i_opd_doc_log_i_update>-shift.
          ls_zopddocsch_i_log_update-ftime              = <zhims_i_opd_doc_log_i_update>-ftime.
          ls_zopddocsch_i_log_update-totime             = <zhims_i_opd_doc_log_i_update>-totime.
          ls_zopddocsch_i_log_update-intervals          = <zhims_i_opd_doc_log_i_update>-intervals.
          ls_zopddocsch_i_log_update-nopat              = <zhims_i_opd_doc_log_i_update>-nopat.
          ls_zopddocsch_i_log_update-availability       = <zhims_i_opd_doc_log_i_update>-availability.
          ls_zopddocsch_i_log_update-zcreatedby         = <zhims_i_opd_doc_log_i_update>-zcreatedby.
          ls_zopddocsch_i_log_update-zcreatedat         = <zhims_i_opd_doc_log_i_update>-zcreatedat.
          ls_zopddocsch_i_log_update-zchangedby         = sy-uname.
          ls_zopddocsch_i_log_update-zchangeat          = ztime.
          ls_zopddocsch_i_log_update-changing_operation = 'UPDATE'.
          ls_zopddocsch_i_log_update-zchngdby           = <zhims_i_opd_doc_log_i_update>-zchngdby.
          ls_zopddocsch_i_log_update-zlcllastchanged    = <zhims_i_opd_doc_log_i_update>-zlcllastchanged.
          ls_zopddocsch_i_log_update-zlastchanged       = <zhims_i_opd_doc_log_i_update>-zlastchanged.
          APPEND ls_zopddocsch_i_log_update TO zopddocsch_i_log_update.
        ENDLOOP.
        IF zopddocsch_i_log_update IS NOT INITIAL.
          INSERT zopddocsch_i_log FROM TABLE @zopddocsch_i_log_update.
        ENDIF.

      ELSEIF  delete-zhims_i_opd_doc_sch_item IS NOT INITIAL.
        zopd_doc_sche_i = CORRESPONDING #( delete-zhims_i_opd_doc_sch_item ).
        LOOP AT zopd_doc_sche_i ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doclog_id_update>).
          ls_zopddocsch_i_log_update-logid              = lv_number.
          ls_zopddocsch_i_log_update-dept               = <zhims_i_opd_doclog_id_update>-dept.
          ls_zopddocsch_i_log_update-docname            = <zhims_i_opd_doclog_id_update>-docname.
          ls_zopddocsch_i_log_update-slno               = <zhims_i_opd_doclog_id_update>-slno.
          ls_zopddocsch_i_log_update-selectday          = <zhims_i_opd_doclog_id_update>-selectday.
          ls_zopddocsch_i_log_update-room               = <zhims_i_opd_doclog_id_update>-room.
          ls_zopddocsch_i_log_update-chamber            = <zhims_i_opd_doclog_id_update>-chamber.
          ls_zopddocsch_i_log_update-shift              = <zhims_i_opd_doclog_id_update>-shift.
          ls_zopddocsch_i_log_update-ftime              = <zhims_i_opd_doclog_id_update>-ftime.
          ls_zopddocsch_i_log_update-totime             = <zhims_i_opd_doclog_id_update>-totime.
          ls_zopddocsch_i_log_update-intervals          = <zhims_i_opd_doclog_id_update>-intervals.
          ls_zopddocsch_i_log_update-nopat              = <zhims_i_opd_doclog_id_update>-nopat.
          ls_zopddocsch_i_log_update-availability       = <zhims_i_opd_doclog_id_update>-availability.
          ls_zopddocsch_i_log_update-zcreatedby         = <zhims_i_opd_doclog_id_update>-zcreatedby.
          ls_zopddocsch_i_log_update-zcreatedat         = <zhims_i_opd_doclog_id_update>-zcreatedat.
          ls_zopddocsch_i_log_update-zchangedby         = sy-uname.
          ls_zopddocsch_i_log_update-zchangeat          = ztime.
          ls_zopddocsch_i_log_update-changing_operation = 'DELETE'.
          ls_zopddocsch_i_log_update-zchngdby           = <zhims_i_opd_doclog_id_update>-zchngdby.
          ls_zopddocsch_i_log_update-zlcllastchanged    = <zhims_i_opd_doclog_id_update>-zlcllastchanged.
          ls_zopddocsch_i_log_update-zlastchanged       = <zhims_i_opd_doclog_id_update>-zlastchanged.
          APPEND ls_zopddocsch_i_log_update TO zopddocsch_i_log_delete.
        ENDLOOP.
        IF zopddocsch_i_log_delete IS NOT INITIAL.
          INSERT zopddocsch_i_log FROM TABLE @zopddocsch_i_log_delete.
        ENDIF.
      ENDIF.

      IF  create-zhims_i_opd_doc_leave IS NOT INITIAL.
        zdoc_sch_leave = CORRESPONDING #( create-zhims_i_opd_doc_leave ).
        LOOP AT zdoc_sch_leave ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doclog_lc_delete>).
          ls_zdoc_sch_lev_log_update-logid                = lv_number.
          ls_zdoc_sch_lev_log_update-dept                 = <zhims_i_opd_doclog_lc_delete>-dept.
          ls_zdoc_sch_lev_log_update-docname              = <zhims_i_opd_doclog_lc_delete>-docname.
          ls_zdoc_sch_lev_log_update-slno                 = <zhims_i_opd_doclog_lc_delete>-slno.
          ls_zdoc_sch_lev_log_update-fromdt               = <zhims_i_opd_doclog_lc_delete>-fromdt.
          ls_zdoc_sch_lev_log_update-todt                 = <zhims_i_opd_doclog_lc_delete>-todt.
          ls_zdoc_sch_lev_log_update-remarks              = <zhims_i_opd_doclog_lc_delete>-remarks.
          ls_zdoc_sch_lev_log_update-zchangedby           = sy-uname.
          ls_zdoc_sch_lev_log_update-zchangeat            = ztime.
          ls_zdoc_sch_lev_log_update-changing_operation   = 'CREATE'.
          APPEND ls_zdoc_sch_lev_log_update TO zdoc_sch_lev_log_create.
        ENDLOOP.
        IF zdoc_sch_lev_log_create IS NOT INITIAL.
          INSERT zdoc_sch_lev_log FROM TABLE @zdoc_sch_lev_log_create.
        ENDIF.
      ELSEIF  update-zhims_i_opd_doc_leave IS NOT INITIAL.
        zdoc_sch_leave = CORRESPONDING #( update-zhims_i_opd_doc_leave ).
        LOOP AT zdoc_sch_leave ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_l_delete>).
          ls_zdoc_sch_lev_log_update-logid                = lv_number.
          ls_zdoc_sch_lev_log_update-dept                 = <zhims_i_opd_doc_log_l_delete>-dept.
          ls_zdoc_sch_lev_log_update-docname              = <zhims_i_opd_doc_log_l_delete>-docname.
          ls_zdoc_sch_lev_log_update-slno                 = <zhims_i_opd_doc_log_l_delete>-slno.
          ls_zdoc_sch_lev_log_update-fromdt               = <zhims_i_opd_doc_log_l_delete>-fromdt.
          ls_zdoc_sch_lev_log_update-todt                 = <zhims_i_opd_doc_log_l_delete>-todt.
          ls_zdoc_sch_lev_log_update-remarks              = <zhims_i_opd_doc_log_l_delete>-remarks.
          ls_zdoc_sch_lev_log_update-zchangedby           = sy-uname.
          ls_zdoc_sch_lev_log_update-zchangeat            = ztime.
          ls_zdoc_sch_lev_log_update-changing_operation   = 'UPDATE'.
          APPEND ls_zdoc_sch_lev_log_update TO zdoc_sch_lev_log_update.
        ENDLOOP.
        IF zdoc_sch_lev_log_update IS NOT INITIAL.
          INSERT zdoc_sch_lev_log FROM TABLE @zdoc_sch_lev_log_update.
        ENDIF.
      ELSEIF  delete-zhims_i_opd_doc_leave IS NOT INITIAL.
        zdoc_sch_leave = CORRESPONDING #( delete-zhims_i_opd_doc_leave ).
        LOOP AT zdoc_sch_leave ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doclog_ld_delete>).
          ls_zdoc_sch_lev_log_update-logid                = lv_number.
          ls_zdoc_sch_lev_log_update-dept                 = <zhims_i_opd_doclog_ld_delete>-dept.
          ls_zdoc_sch_lev_log_update-docname              = <zhims_i_opd_doclog_ld_delete>-docname.
          ls_zdoc_sch_lev_log_update-slno                 = <zhims_i_opd_doclog_ld_delete>-slno.
          ls_zdoc_sch_lev_log_update-fromdt               = <zhims_i_opd_doclog_ld_delete>-fromdt.
          ls_zdoc_sch_lev_log_update-todt                 = <zhims_i_opd_doclog_ld_delete>-todt.
          ls_zdoc_sch_lev_log_update-remarks              = <zhims_i_opd_doclog_ld_delete>-remarks.
          ls_zdoc_sch_lev_log_update-zchangedby           = sy-uname.
          ls_zdoc_sch_lev_log_update-zchangeat            = ztime.
          ls_zdoc_sch_lev_log_update-changing_operation   = 'DELETE'.
          APPEND ls_zdoc_sch_lev_log_update TO zdoc_sch_lev_log_delete.
        ENDLOOP.
        IF zdoc_sch_lev_log_delete IS NOT INITIAL.
          INSERT zdoc_sch_lev_log FROM TABLE @zdoc_sch_lev_log_delete.
        ENDIF.

      ENDIF.
    ENDIF.


*              **************DELETE***************************

    IF  delete-zhims_i_opd_doc_sch_hd IS NOT INITIAL.

      zopd_doc_sche = CORRESPONDING #( delete-zhims_i_opd_doc_sch_hd ).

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


      LOOP AT zopd_doc_sche ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doc_log_delete>).
        GET TIME STAMP FIELD ztime.
        ls_zopd_doc_sch_log_update-logid             = lv_number.
        ls_zopd_doc_sch_log_update-dept              = <zhims_i_opd_doc_log_delete>-dept.
        ls_zopd_doc_sch_log_update-docname           = <zhims_i_opd_doc_log_delete>-docname.
        ls_zopd_doc_sch_log_update-docid             = <zhims_i_opd_doc_log_delete>-docid.
        ls_zopd_doc_sch_log_update-zcreatedby        = <zhims_i_opd_doc_log_delete>-zcreatedby.
        ls_zopd_doc_sch_log_update-zcreatedat        = <zhims_i_opd_doc_log_delete>-zcreatedat.
        ls_zopd_doc_sch_log_update-zchngdby          = <zhims_i_opd_doc_log_delete>-zchngdby.
        ls_zopd_doc_sch_log_update-zchangedby        = sy-uname.
        ls_zopd_doc_sch_log_update-zchangeat         = ztime.
        ls_zopd_doc_sch_log_update-changing_operation = 'DELETE'.
        ls_zopd_doc_sch_log_update-zlcllastchanged = <zhims_i_opd_doc_log_delete>-zlcllastchanged.
        ls_zopd_doc_sch_log_update-zlastchanged = <zhims_i_opd_doc_log_delete>-zlastchanged.
        APPEND ls_zopd_doc_sch_log_update TO zopd_doc_sch_log_delete.
      ENDLOOP.
      IF zopd_doc_sch_log_delete IS NOT INITIAL.
        INSERT zopd_doc_sch_log FROM TABLE @zopd_doc_sch_log_delete.
      ENDIF.



      IF  delete-zhims_i_opd_doc_sch_item IS NOT INITIAL.
        zopd_doc_sche_i = CORRESPONDING #( delete-zhims_i_opd_doc_sch_item ).
        LOOP AT zopd_doc_sche_i ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doclog_id_delete>).
          ls_zopddocsch_i_log_update-logid              = lv_number.
          ls_zopddocsch_i_log_update-dept               = <zhims_i_opd_doclog_id_delete>-dept.
          ls_zopddocsch_i_log_update-docname            = <zhims_i_opd_doclog_id_delete>-docname.
          ls_zopddocsch_i_log_update-slno               = <zhims_i_opd_doclog_id_delete>-slno.
          ls_zopddocsch_i_log_update-selectday          = <zhims_i_opd_doclog_id_delete>-selectday.
          ls_zopddocsch_i_log_update-room               = <zhims_i_opd_doclog_id_delete>-room.
          ls_zopddocsch_i_log_update-chamber            = <zhims_i_opd_doclog_id_delete>-chamber.
          ls_zopddocsch_i_log_update-shift              = <zhims_i_opd_doclog_id_delete>-shift.
          ls_zopddocsch_i_log_update-ftime              = <zhims_i_opd_doclog_id_delete>-ftime.
          ls_zopddocsch_i_log_update-totime             = <zhims_i_opd_doclog_id_delete>-totime.
          ls_zopddocsch_i_log_update-intervals          = <zhims_i_opd_doclog_id_delete>-intervals.
          ls_zopddocsch_i_log_update-nopat              = <zhims_i_opd_doclog_id_delete>-nopat.
          ls_zopddocsch_i_log_update-availability       = <zhims_i_opd_doclog_id_delete>-availability.
          ls_zopddocsch_i_log_update-zcreatedby         = <zhims_i_opd_doclog_id_delete>-zcreatedby.
          ls_zopddocsch_i_log_update-zcreatedat         = <zhims_i_opd_doclog_id_delete>-zcreatedat.
          ls_zopddocsch_i_log_update-zchangedby         = sy-uname.
          ls_zopddocsch_i_log_update-zchangeat          = ztime.
          ls_zopddocsch_i_log_update-changing_operation = 'DELETE'.
          ls_zopddocsch_i_log_update-zchngdby           = <zhims_i_opd_doclog_id_delete>-zchngdby.
          ls_zopddocsch_i_log_update-zlcllastchanged    = <zhims_i_opd_doclog_id_delete>-zlcllastchanged.
          ls_zopddocsch_i_log_update-zlastchanged       = <zhims_i_opd_doclog_id_delete>-zlastchanged.
          APPEND ls_zopddocsch_i_log_update TO zopddocsch_i_log_delete.
        ENDLOOP.

        IF zopddocsch_i_log_delete IS NOT INITIAL.
          INSERT zopddocsch_i_log FROM TABLE @zopddocsch_i_log_delete.
        ENDIF.

      ENDIF.

      IF   delete-zhims_i_opd_doc_leave IS NOT INITIAL.
        zdoc_sch_leave = CORRESPONDING #( delete-zhims_i_opd_doc_leave ).
        LOOP AT zdoc_sch_leave ASSIGNING FIELD-SYMBOL(<zhims_i_opd_doclog_l_delete>).
          ls_zdoc_sch_lev_log_update-logid                = lv_number.
          ls_zdoc_sch_lev_log_update-dept                 = <zhims_i_opd_doclog_l_delete>-dept.
          ls_zdoc_sch_lev_log_update-docname              = <zhims_i_opd_doclog_l_delete>-docname.
          ls_zdoc_sch_lev_log_update-slno                 = <zhims_i_opd_doclog_l_delete>-slno.
          ls_zdoc_sch_lev_log_update-fromdt               = <zhims_i_opd_doclog_l_delete>-fromdt.
          ls_zdoc_sch_lev_log_update-todt                 = <zhims_i_opd_doclog_l_delete>-todt.
          ls_zdoc_sch_lev_log_update-remarks              = <zhims_i_opd_doclog_l_delete>-remarks.
          ls_zdoc_sch_lev_log_update-zchangedby           = sy-uname.
          ls_zdoc_sch_lev_log_update-zchangeat            = ztime.
          ls_zdoc_sch_lev_log_update-changing_operation   = 'DELETE'.
          APPEND ls_zdoc_sch_lev_log_update TO zdoc_sch_lev_log_delete.
        ENDLOOP.
        IF zdoc_sch_lev_log_delete IS NOT INITIAL.
          INSERT zdoc_sch_lev_log FROM TABLE @zdoc_sch_lev_log_delete.
        ENDIF.

      ENDIF.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_doc_leave DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS leaveassign FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_doc_leave~leaveassign.
    METHODS deleteslot FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_doc_leave~deleteslot.

ENDCLASS.

CLASS lhc_zhims_i_opd_doc_leave IMPLEMENTATION.

  METHOD leaveassign.
    DATA: lv_bool TYPE abap_boolean.
*    ************************************************************
*    TRY.
*        data(lv_user) = cl_abap_context_info=>get_user_business_partner_id( ).
*      CATCH cx_abap_context_info_error.
*        "handle exception
*    ENDTRY.
*    SELECT SINGLE location from zuser_c_location WHERE UserId = @lv_user INTO @DATA(l_location).
*   *************************************************************
    READ ENTITIES OF zhims_i_opd_doc_sch_hd IN LOCAL MODE
    ENTITY zhims_i_opd_doc_sch_hd BY \_leave ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_leave)
    ENTITY zhims_i_opd_doc_sch_hd BY \_child ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_doc_sch).

    LOOP AT lt_leave INTO DATA(ls_leave).
      LOOP AT lt_doc_sch INTO DATA(ls_doc_sch).
        IF ls_doc_sch-selectday GE ls_leave-fromdt AND ls_doc_sch-selectday LE ls_leave-todt.
          lv_bool = 'X'.
        ENDIF.
        MODIFY ENTITY IN LOCAL MODE zhims_i_opd_doc_sch_item
        UPDATE FIELDS ( availability )
        WITH VALUE #( (          %key = ls_doc_sch-%key
                                 %is_draft = ls_doc_sch-%is_draft
                               availability = lv_bool
                             %control = VALUE #(
                            availability    = if_abap_behv=>mk-on

                           ) ) ) .
        CLEAR lv_bool.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD deleteslot.
    DATA(obj_slot) = NEW zcl_slots_api_handler(  ).
    DATA ls_doctor TYPE yctb_scom_api_v4=>tys_zhims_c_opd_ctbtype.
    DATA lt_doctor TYPE TABLE OF yctb_scom_api_v4=>tys_zhims_c_opd_ctbtype.

    READ ENTITIES OF zhims_i_opd_doc_sch_hd IN LOCAL MODE
     ENTITY zhims_i_opd_doc_sch_hd ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(lt_header)
     ENTITY zhims_i_opd_doc_sch_hd BY \_leave ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(lt_item).
    SELECT doctorid,zbookdate FROM zopd_ctb INTO TABLE @DATA(it_ctb).

    IF lt_header IS NOT INITIAL.
      ls_doctor-doctorid = lt_header[ 1 ]-docid.
      ls_doctor-docname = lt_header[ 1 ]-docname.

      ls_doctor-has_active_entity = abap_true.
      ls_doctor-is_active_entity = abap_true.
      ls_doctor-has_draft_entity = abap_true.

      IF lt_item IS NOT INITIAL.

        LOOP AT lt_item INTO DATA(ls_item).
          LOOP AT it_ctb INTO DATA(wa_ctb) WHERE doctorid = ls_doctor-doctorid.
            IF wa_ctb-zbookdate LE ls_item-todt AND wa_ctb-zbookdate GE ls_item-fromdt.
              ls_doctor-zbookdate = wa_ctb-zbookdate.
              APPEND ls_doctor TO lt_doctor.
            ENDIF.
          ENDLOOP.
        ENDLOOP.


      ENDIF.
      CLEAR: ls_doctor.
    ENDIF.
**************************************************************************************
    DELETE ADJACENT DUPLICATES FROM lt_doctor COMPARING zbookdate.
    LOOP AT lt_doctor INTO ls_doctor.



      TRY.
          DATA(result) = obj_slot->doctorheaderdelete( ls_doctor  = ls_doctor ).
          CLEAR:ls_doctor.


        CATCH cx_static_check.
      ENDTRY.

    ENDLOOP.
***************************************************************************************


  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_doc_sch_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS createslot FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_doc_sch_item~createslot.
    METHODS calslot IMPORTING fromtime        TYPE timestampl
                              totime          TYPE timestampl
                              interval        TYPE numc5
                    RETURNING VALUE(slot_val) TYPE timestampl  .

ENDCLASS.

CLASS lhc_zhims_i_opd_doc_sch_item IMPLEMENTATION.

  METHOD createslot.

    DATA(obj_slot) = NEW zcl_slots_api_handler(  ).
    DATA lt_doctor TYPE TABLE OF yctb_scom_api_v4=>tys_zhims_c_opd_ctbtype.
    DATA ls_doctor TYPE yctb_scom_api_v4=>tys_zhims_c_opd_ctbtype.
    DATA lt_slots TYPE TABLE OF yctb_scom_api_v4=>tys_zhims_c_opd_ctb_slotstype.
    DATA lt_slots2 TYPE TABLE OF yctb_scom_api_v4=>tys_zhims_c_opd_ctb_slotstype.
    DATA: ls_slots TYPE yctb_scom_api_v4=>tys_zhims_c_opd_ctb_slotstype.
*          ls_item  TYPE zhims_i_opd_doc_sch_item.
    DATA from_tmstmpl TYPE timestampl.
    DATA to_tmstmpl TYPE  timestampl.
    DATA interval TYPE numc5.
    DATA slots TYPE timestampl.
    DATA slotchar TYPE timn.
    DATA fromn TYPE timn.
    DATA ton TYPE timn.
    DATA: flag     TYPE i,
          tb_id_dt TYPE zhims_i_opd_ctb_slots-telebookingid.
    DATA : c_min  TYPE i VALUE 1000000,
           c_max  TYPE i VALUE 1999999,
           c_code TYPE char03 VALUE 'CTB'.



    READ ENTITIES OF zhims_i_opd_doc_sch_hd IN LOCAL MODE
    ENTITY zhims_i_opd_doc_sch_hd ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_header)
    ENTITY zhims_i_opd_doc_sch_hd BY \_child ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_item).

    DATA(lvdept) = lt_header[ 1 ]-dept.


    SELECT SINGLE description FROM zi_specializationtext WHERE type = @lvdept INTO @DATA(lv_spec).
    SELECT MAX( telebookingid ) FROM zopd_ctb_slots INTO @DATA(tb_id).
    DATA(id_max) = CONV i( tb_id+3(7) ).
    IF id_max  LT c_min.
      id_max = c_min.
    ENDIF.

    IF lt_header IS NOT INITIAL.
      ls_doctor-doctorid = lt_header[ 1 ]-docid.
      ls_doctor-docname = lt_header[ 1 ]-docname.
      ls_doctor-spec = lv_spec.
      ls_doctor-location = lt_header[ 1 ]-location.
      ls_doctor-has_active_entity = abap_true.
      ls_doctor-is_active_entity = abap_true.
      ls_doctor-has_draft_entity = abap_true.


      IF lt_item IS NOT INITIAL.

        LOOP AT lt_item INTO DATA(ls_item).



          fromn = ls_item-ftime.
          ton = ls_item-totime.
          from_tmstmpl = ls_item-selectday && fromn.
          to_tmstmpl = ls_item-selectday && ton.
          interval = ls_item-intervals.
          DATA tempslot TYPE c LENGTH 40.
          DATA tempslotprev TYPE c LENGTH 40.
          DO ls_item-nopat TIMES.

            DATA(slots_val) = calslot( fromtime = from_tmstmpl totime = to_tmstmpl interval = interval ).
            CONVERT TIME STAMP slots_val  TIME ZONE '  ' INTO TIME DATA(slottime).
            CONVERT TIME STAMP from_tmstmpl  TIME ZONE '  ' INTO TIME DATA(slottimeprv).
            from_tmstmpl = slots_val.
            tempslot = CONV #( slottime ).
            tempslotprev = CONV #( slottimeprv ).
**********************************************************telebooking id ********************************************

            id_max += 1.
            DATA(new_id) = |{ c_code }|  && |{ id_max }| .

*****************************************************************************************************************************
            ls_slots-slot = |Slot - { tempslotprev+0(2) } : { tempslotprev+2(2) } to { tempslot+0(2) } : { tempslot+2(2) }|.
            ls_slots-doctorid = ls_doctor-doctorid .
            ls_slots-location = ls_doctor-location.
            ls_slots-bookdate = ls_item-selectday.
            ls_slots-telebookingid = new_id.
            ls_slots-has_active_entity = abap_true.
            ls_slots-is_active_entity = abap_true.
            ls_slots-has_draft_entity = abap_true.

            APPEND ls_slots TO lt_slots.

            CLEAR : ls_slots, tempslot, tempslotprev.
          ENDDO.
          ls_doctor-zbookdate = ls_item-selectday.
          APPEND ls_doctor TO lt_doctor.
        ENDLOOP.



      ENDIF.

    ENDIF.
**************************************************************************************
    DELETE ADJACENT DUPLICATES FROM lt_doctor COMPARING zbookdate.
    LOOP AT lt_doctor INTO ls_doctor.
      LOOP AT lt_slots ASSIGNING FIELD-SYMBOL(<ls_slots>) WHERE bookdate = ls_doctor-zbookdate.
        APPEND <ls_slots> TO lt_slots2.
      ENDLOOP.

      TRY.
          DATA(result) = obj_slot->doctorslotcreate( ls_doctor = ls_doctor
                                                     lt_slots = lt_slots2  ).
          CLEAR:lt_slots2.


        CATCH cx_static_check.
      ENDTRY.

    ENDLOOP.
***************************************************************************************
  ENDMETHOD.

  METHOD calslot.
    DATA tempslot TYPE c LENGTH 10.
    DATA tempslotprev TYPE c LENGTH 10.
    DATA(intervalinsecs) = CONV i( interval * 60 ).
    slot_val =  cl_abap_tstmp=>add_to_short( tstmp = fromtime secs = intervalinsecs  ) .

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_doc_sch_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_opd_doc_sch_hd RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_opd_doc_sch_hd RESULT result.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_doc_sch_hd~uploadexcel.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_opd_doc_sch_hd RESULT result.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_doc_sch_hd\_child.

*    METHODS earlynumbering_cba_leave FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_opd_doc_sch_hd\_leave.

ENDCLASS.

CLASS lhc_zhims_i_opd_doc_sch_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT slno , dept, docname FROM zopd_doc_sch_idt
      FOR ALL ENTRIES IN @entities
      WHERE docname = @entities-docname
      AND dept = @entities-dept
       INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE dept = @ls_final_key-dept
    AND docname = @ls_final_key-docname

       INTO @DATA(lv_itemno).
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-slno = lv_itemno.
        ls_item-dept = ls_final_key-dept.
        ls_item-docname = ls_final_key-docname.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_opd_doc_sch_item.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

*  METHOD earlynumbering_cba_leave.
**    SELECT slno , dept, docname FROM zdoc_sch_leavedt
**        FOR ALL ENTRIES IN @entities
**        WHERE docname = @entities-docname
**        AND dept = @entities-dept
**         INTO TABLE @DATA(lt_tab).
**
**    DATA(lt_final_keys) = entities.
**    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
**
**
**      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
**       WHERE dept = @ls_final_key-dept
**    AND docname = @ls_final_key-docname
**
**       INTO @DATA(lv_itemno).
**      LOOP AT ls_final_key-%target INTO DATA(ls_item).
**
**        lv_itemno += 1.
**        ls_item-slno = lv_itemno.
**        ls_item-dept = ls_final_key-dept.
**        ls_item-docname = ls_final_key-docname.
**
**        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_opd_doc_leave.
**      ENDLOOP.
**    ENDLOOP.
*  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDDRSCH'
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
    IF  requested_authorizations-%action-uploadexcel = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-uploadexcel =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-uploadexcel =  if_abap_behv=>auth-unauthorized .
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

  METHOD uploadexcel.
    TYPES: BEGIN OF ty_doc_hdr,
             dept     TYPE zdept,
             docname  TYPE zdoc_name,
             docid    TYPE c LENGTH 20,
             location TYPE zlocation,
           END OF ty_doc_hdr,
           BEGIN OF ty_schedule,
             selectday TYPE zdate,
             room      TYPE zroom,
             chamber   TYPE zchamber,
             shift     TYPE zshift,
             ftime     TYPE ztime,
             totime    TYPE ztime,
             intervals TYPE c LENGTH 20,
             nopat     TYPE c LENGTH 15,
*             availability TYPE abap_boolean,
           END OF ty_schedule,
           BEGIN OF ty_leave,
             slno    TYPE zslno,
             fromdt  TYPE zdate,
             todt    TYPE zdate,
             remarks TYPE zremark,
           END OF ty_leave.
    DATA lt_doc_hdr_excel TYPE TABLE FOR CREATE zhims_i_opd_doc_sch_hd.
    DATA lt_schedule_excel TYPE TABLE FOR CREATE zhims_i_opd_doc_sch_hd\_child.
    DATA lt_leave_excel TYPE TABLE FOR CREATE zhims_i_opd_doc_sch_hd\_leave.
    DATA ls_doc_hdr_excel LIKE LINE OF lt_doc_hdr_excel.
    DATA ls_schedule_excel LIKE LINE OF lt_schedule_excel.
    DATA ls_leave_excel LIKE LINE OF lt_leave_excel.
    DATA:  lt_doc_hdr TYPE TABLE OF ty_doc_hdr.
    DATA: lt_schedule TYPE TABLE OF ty_schedule.
    DATA:  lt_leave TYPE TABLE OF ty_leave.

    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_doc_hdr_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |DOCTOR| ).
      DATA(lo_leave_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |LEAVE| ).
      DATA(lo_schedule_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |SCHEDULE| ).

      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
      IF lo_doc_hdr_ws IS NOT INITIAL.

        lo_doc_hdr_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_doc_hdr ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lo_leave_ws IS NOT INITIAL.
        lo_leave_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_leave ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lo_schedule_ws IS NOT INITIAL.
        lo_schedule_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_schedule ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lt_doc_hdr IS NOT INITIAL.
        LOOP AT lt_doc_hdr ASSIGNING FIELD-SYMBOL(<fs_doc>).
          SELECT SINGLE * FROM zhims_i_opd_doc_sch_hd WHERE dept = @<fs_doc>-dept AND docname = @<fs_doc>-docname
            AND location = @<fs_doc>-location AND docid = @<fs_doc>-docid INTO @DATA(exist_doc).

          ls_doc_hdr_excel-%cid = <fs_doc>-dept && <fs_doc>-docname && <fs_doc>-location.
          ls_doc_hdr_excel-dept = <fs_doc>-dept.
          ls_doc_hdr_excel-docname = <fs_doc>-docname.
          ls_doc_hdr_excel-location = <fs_doc>-location.
          ls_doc_hdr_excel-docid = <fs_doc>-docid.
          APPEND ls_doc_hdr_excel TO lt_doc_hdr_excel.

          " For Service
          IF exist_doc IS NOT INITIAL.
            CLEAR ls_doc_hdr_excel-%cid .
          ENDIF.
          LOOP AT lt_leave INTO DATA(ls_leave).
            SELECT SINGLE * FROM zdoc_sch_leave WHERE dept = @<fs_doc>-dept AND docname = @<fs_doc>-docname
            AND location = @<fs_doc>-location AND fromdt = @ls_leave-fromdt INTO @DATA(exist_leave).
            IF exist_leave IS INITIAL.
              ls_leave_excel = VALUE #(

                                          %cid_ref = ls_doc_hdr_excel-%cid
                                          docname = ls_doc_hdr_excel-docname
                                          dept = ls_doc_hdr_excel-dept
                                          location = ls_doc_hdr_excel-location

                                          %target = VALUE #(
                                               (
                                                  %cid = ls_doc_hdr_excel-docname && ls_doc_hdr_excel-dept && ls_doc_hdr_excel-location && ls_leave-slno
                                                  %key-docname = ls_doc_hdr_excel-docname
                                                  %key-dept  = ls_doc_hdr_excel-dept
                                                  %key-location = ls_doc_hdr_excel-location
*                                                %key-Slno =
                                                  slno       = ls_leave-slno
                                                 fromdt    = ls_leave-fromdt
                                                 todt    = ls_leave-todt
                                                 remarks = ls_leave-remarks
            )
        ) ).
              APPEND ls_leave_excel TO lt_leave_excel.
            ENDIF.
            CLEAR: ls_leave_excel, exist_leave.
          ENDLOOP.
          " For Bed
          LOOP AT lt_schedule INTO DATA(ls_schedule).
            SELECT SINGLE * FROM zopd_doc_sche_i WHERE dept = @<fs_doc>-dept AND docname = @<fs_doc>-docname
              AND location = @<fs_doc>-location AND selectday = @ls_schedule-selectday INTO @DATA(exist_schedule).
            IF exist_schedule IS INITIAL.
              ls_schedule_excel = VALUE #(
                                  %cid_ref = ls_doc_hdr_excel-%cid
                                  docname = ls_doc_hdr_excel-docname
                                  dept = ls_doc_hdr_excel-dept
                                  location = ls_doc_hdr_excel-location

                                  %target = VALUE #(
                                       (
                                         %cid = ls_doc_hdr_excel-docname && ls_doc_hdr_excel-dept && ls_doc_hdr_excel-location && ls_schedule-selectday
                                         %key-dept = ls_doc_hdr_excel-dept
                                         %key-docname = ls_doc_hdr_excel-docname
                                         %key-selectday = ls_schedule-selectday
                                         %key-location = ls_doc_hdr_excel-location

                                         room   = ls_schedule-room
                                         chamber  = ls_schedule-chamber
                                        ftime = ls_schedule-ftime
                                         totime      = ls_schedule-totime
                                         intervals      = ls_schedule-intervals
                                         nopat      = ls_schedule-nopat

                                         )
                                         ) ).
              APPEND ls_schedule_excel TO lt_schedule_excel.
            ENDIF.

            CLEAR: ls_schedule_excel, exist_schedule.
          ENDLOOP.

          IF exist_doc IS INITIAL.
            MODIFY ENTITIES OF zhims_i_opd_doc_sch_hd IN LOCAL MODE
            ENTITY zhims_i_opd_doc_sch_hd
            CREATE FIELDS ( dept docname location docid ) WITH lt_doc_hdr_excel
            CREATE BY \_child
              FIELDS
            ( dept docname location availability chamber ftime intervals nopat room selectday totime ) WITH lt_schedule_excel
            CREATE BY \_leave  FIELDS
            ( dept docname location slno  fromdt remarks todt ) WITH lt_leave_excel
            FAILED DATA(lt_failed_mu)
            REPORTED DATA(lt_reported_mu).
            CLEAR: ls_doc_hdr_excel, exist_doc.
          ELSEIF exist_doc IS NOT INITIAL.
            MODIFY ENTITIES OF zhims_i_opd_doc_sch_hd IN LOCAL MODE
                        ENTITY zhims_i_opd_doc_sch_hd
*                        CREATE FIELDS ( dept docname location docid ) WITH lt_doc_hdr_excel
                        CREATE BY \_child
                          FIELDS
                        ( dept docname location availability chamber ftime intervals nopat room selectday totime ) WITH lt_schedule_excel
                        CREATE BY \_leave  FIELDS
                        ( dept docname location slno  fromdt remarks todt ) WITH lt_leave_excel
                        FAILED lt_failed_mu
                        REPORTED lt_reported_mu.
            CLEAR: ls_doc_hdr_excel, exist_doc.
          ENDIF.
        ENDLOOP.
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
    WHERE appname = 'OPDDRSCH'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_opd_doc_sch_hd IN LOCAL MODE
    ENTITY zhims_i_opd_doc_sch_hd ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_docsch).
    LOOP AT it_docsch INTO DATA(wa_docsch).
      SELECT SINGLE * FROM zopd_doc_sche WHERE dept = @wa_docsch-dept AND docname = @wa_docsch-docname
        INTO @DATA(schedule_db).
      APPEND VALUE #(
            %tky = wa_docsch-%tky

            %update = COND #( WHEN ls_auth-updateflag = abap_true OR schedule_db IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )
            %action-edit = COND #( WHEN ls_auth-updateflag = abap_true OR schedule_db IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )
            %delete = COND #( WHEN ls_auth-deleteflag = abap_true OR schedule_db IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )
            ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
