CLASS lhc_zhims_i_yipd_phar_con_rcv DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_yipd_phar_con_rcv RESULT result.
    METHODS received FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_yipd_phar_con_rcv~received.
    METHODS consumqty FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_yipd_phar_con_rcv~consumqty.

ENDCLASS.

CLASS lhc_zhims_i_yipd_phar_con_rcv IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD received.
    DATA : failed_error LIKE LINE OF failed-zhims_i_yipd_phar_con_rcv,
           report_error LIKE LINE OF reported-zhims_i_yipd_phar_con_rcv.
    READ ENTITIES OF zhims_i_yipd_phar_con_rcv IN LOCAL MODE
    ENTITY zhims_i_yipd_phar_con_rcv ALL FIELDS WITH CORRESPONDING #( keys )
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
      IF wa_con-recvconsumqty IS NOT INITIAL AND wa_con-recvconsumtype IS NOT INITIAL.
        MODIFY ENTITIES OF zhims_i_yipd_phar_con_rcv IN LOCAL MODE
        ENTITY zhims_i_yipd_phar_con_rcv UPDATE FIELDS ( recptby recptdate recpttime )
        WITH VALUE #( (
        %tky     =  wa_con-%tky
        recptby   = username
        recptdate = system_date
        recpttime = system_time

        %control-recptby     = if_abap_behv=>mk-on
        %control-recptdate   = if_abap_behv=>mk-on
        %control-recpttime   = if_abap_behv=>mk-on

         ) ).
          report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-success
                                                        text       =  |Received Successfully!!!|   ).

        APPEND report_error  TO reported-zhims_i_yipd_phar_con_rcv.
      ELSE.
        failed_error-%key = wa_con-%key.
        report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       =  |Maintain Quantity and Unit Name|   ).

        APPEND report_error  TO reported-zhims_i_yipd_phar_con_rcv.
        APPEND failed_error TO failed-zhims_i_yipd_phar_con_rcv.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD consumqty.
    DATA : failed_error LIKE LINE OF failed-zhims_i_yipd_phar_con_rcv,
           report_error LIKE LINE OF reported-zhims_i_yipd_phar_con_rcv.
    READ ENTITIES OF zhims_i_yipd_phar_con_rcv IN LOCAL MODE
    ENTITY zhims_i_yipd_phar_con_rcv ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_con).
    LOOP AT it_con INTO DATA(wa_con).
      IF wa_con-recvconsumqty IS INITIAL AND wa_con-recvconsumtype IS INITIAL.
      failed_error-%key = wa_con-%key.
        report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       =  |Maintain Quantity and Unit Name|   ).

        APPEND report_error  TO reported-zhims_i_yipd_phar_con_rcv.
        APPEND failed_error TO failed-zhims_i_yipd_phar_con_rcv.
        ELSEIF wa_con-recvconsumqty > wa_con-consumqty  .
         failed_error-%key = wa_con-%key.
        report_error-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       =  |Exceed received Quantity|   ).

        APPEND report_error  TO reported-zhims_i_yipd_phar_con_rcv.
        APPEND failed_error TO failed-zhims_i_yipd_phar_con_rcv.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
