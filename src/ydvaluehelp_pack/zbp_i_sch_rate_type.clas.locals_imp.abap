CLASS lhc_zi_sch_rate_type DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_sch_rate_type RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_zi_sch_rate_type IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
