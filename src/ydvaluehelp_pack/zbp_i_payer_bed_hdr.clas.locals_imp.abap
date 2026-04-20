

CLASS lhc_ZI_PAYER_BED_HDR DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_payer_bed_hdr RESULT result.

ENDCLASS.

CLASS lhc_ZI_PAYER_BED_HDR IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS. "t
