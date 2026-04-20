CLASS lhc_ZI_BOOKING_CATE DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_booking_cate RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_ZI_BOOKING_CATE IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
