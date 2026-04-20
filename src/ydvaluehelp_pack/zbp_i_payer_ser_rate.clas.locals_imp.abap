CLASS lhc_ZI_PAYER_SER_RATE DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_payer_ser_rate RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_ZI_PAYER_SER_RATE IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
