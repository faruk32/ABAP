CLASS lhc_zhims_i_zemr_intl_treat DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zemr_intl_treat RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_zemr_intl_treat IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
