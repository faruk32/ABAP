CLASS lhc_ZHIMS_I_BM_SERPAPP DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_bm_serpapp RESULT result.

ENDCLASS.

CLASS lhc_ZHIMS_I_BM_SERPAPP IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
