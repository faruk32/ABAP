CLASS lhc_ZI_DEPT_TY DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_dept_ty RESULT result.
**********************************************************************
ENDCLASS.

CLASS lhc_ZI_DEPT_TY IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
