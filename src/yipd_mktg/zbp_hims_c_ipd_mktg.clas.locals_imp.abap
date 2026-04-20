CLASS lhc_zhims_c_ipd_mktg DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_c_ipd_mktg RESULT result.

ENDCLASS.

CLASS lhc_zhims_c_ipd_mktg IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
