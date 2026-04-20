CLASS lhc_ZI_COUNSELLOR_TY DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_counsellor_ty RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_ZI_COUNSELLOR_TY IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
