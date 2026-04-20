CLASS lhc_ZHIMS_I_EMR_NRL_INT_TREAT DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_emr_nrl_int_treat RESULT result.
    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_emr_nrl_int_treat~sys_fields.

ENDCLASS.

CLASS lhc_ZHIMS_I_EMR_NRL_INT_TREAT IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD sys_fields.

  DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_emr_nrl_int_treat,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_emr_nrl_int_treat,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_emr_nrl_int_treat.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zhims_i_emr_nrl_int_treat IN LOCAL MODE
    ENTITY zhims_i_emr_nrl_int_treat  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(int_treat)
     FAILED DATA(int_treat_read_failed).


    MODIFY ENTITIES OF zhims_i_emr_nrl_int_treat IN LOCAL MODE
   ENTITY zhims_i_emr_nrl_int_treat

   UPDATE
   FIELDS ( zdate ztime ) WITH
     VALUE #( FOR emr IN int_treat (

                   %key = emr-%key
                   %is_draft = emr-%is_draft
                   Patientid = emr-Patientid
                   Episodeid = emr-Episodeid
                   zdate = sys_date
                   ztime = systime_local

                %control = VALUE #(

                   zdate    = if_abap_behv=>mk-on
                   ztime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.

  ENDMETHOD.

ENDCLASS.
