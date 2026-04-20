CLASS lhc_zhims_c_ipd_ins DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_c_ipd_ins RESULT result.

ENDCLASS.

CLASS lhc_zhims_c_ipd_ins IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
