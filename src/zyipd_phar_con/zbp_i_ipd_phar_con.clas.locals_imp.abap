CLASS lhc_zhims_i_ipd_phar_con DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_phar_con RESULT result.
    METHODS sending FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_phar_con~sending.
    METHODS consumqty FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_phar_con~consumqty.

ENDCLASS.

CLASS lhc_zhims_i_ipd_phar_con IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD sending.
    DATA : failed_error LIKE LINE OF failed-zhims_i_ipd_phar_con,
           report_error LIKE LINE OF reported-zhims_i_ipd_phar_con.
    READ ENTITIES OF zhims_i_ipd_phar_con IN LOCAL MODE
    ENTITY zhims_i_ipd_phar_con ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_con).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(system_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(system_date).
    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    LOOP AT it_con INTO DATA(wa_con).
      IF wa_con-consumqty IS NOT INITIAL AND wa_con-consumtype IS NOT INITIAL.
        MODIFY ENTITIES OF zhims_i_ipd_phar_con IN LOCAL MODE
        ENTITY zhims_i_ipd_phar_con UPDATE FIELDS ( sendby senddate sendtime sendflag Recvconsumtype   )
        WITH VALUE #( (
        %tky     =  wa_con-%tky
        sendby   = username
        senddate = system_date
        sendtime = system_time
        sendflag = abap_true
        Recvconsumtype = wa_con-Consumtype
        %control-sendby         = if_abap_behv=>mk-on
        %control-senddate       = if_abap_behv=>mk-on
        %control-sendtime       = if_abap_behv=>mk-on
        %control-sendflag       = if_abap_behv=>mk-on
        %control-Recvconsumtype = if_abap_behv=>mk-on
         ) ).
         report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-success
                                                        text       =  |Send Successfully!!!|   ).

        APPEND report_error  TO reported-zhims_i_ipd_phar_con.
      ELSE.
        failed_error-%key = wa_con-%key.
        report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       =  |Maintain Quantity and Unit Name|   ).

        APPEND report_error  TO reported-zhims_i_ipd_phar_con.
        APPEND failed_error TO failed-zhims_i_ipd_phar_con.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD consumqty.
    DATA : failed_error LIKE LINE OF failed-zhims_i_ipd_phar_con,
           report_error LIKE LINE OF reported-zhims_i_ipd_phar_con.
    READ ENTITIES OF zhims_i_ipd_phar_con IN LOCAL MODE
      ENTITY zhims_i_ipd_phar_con ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_con).
    LOOP AT it_con INTO DATA(wa_con).
      IF wa_con-consumqty IS INITIAL AND wa_con-consumtype IS INITIAL.
        failed_error-%key = wa_con-%key.
        report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       =  |Maintain Quantity and Unit Name|   ).

        APPEND report_error  TO reported-zhims_i_ipd_phar_con.
        APPEND failed_error TO failed-zhims_i_ipd_phar_con.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
