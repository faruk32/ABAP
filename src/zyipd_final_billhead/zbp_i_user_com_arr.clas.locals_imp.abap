CLASS lhc_zi_user_com_arr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_user_com_arr RESULT result.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zi_user_com_arr.

ENDCLASS.

CLASS lhc_zi_user_com_arr IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
   DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zi_user_com_arr, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zi_user_com_arr,
          reported_resp TYPE RESPONSE FOR REPORTED zi_user_com_arr.
    SELECT MAX( slno ) FROM zuser_com_arrdt INTO @DATA(latest_slno).     "Fetching the latest bill no.
    LOOP AT entities INTO DATA(entity).

      latest_slno += 1.
      entity-slno = latest_slno.

      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zi_user_com_arr.

    ENDLOOP.
    CLEAR latest_slno.
  ENDMETHOD.

ENDCLASS.
