*CLASS lhc_zi_maintain_ipd_pack DEFINITION INHERITING FROM cl_abap_behavior_handler.
*
*  PRIVATE SECTION.

*    METHODS gen_matdesc FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zi_maintain_ipd_pack~gen_matdesc.

*ENDCLASS.

*CLASS lhc_zi_maintain_ipd_pack IMPLEMENTATION.

*  METHOD gen_matdesc.
*    READ ENTITIES OF zi_billhead_hierarchy_hd IN LOCAL MODE
*    ENTITY zi_billhead_hierarchy_hd ALL FIELDS WITH
*    CORRESPONDING #( keys )
*    RESULT DATA(lt_result).
*    MODIFY ENTITIES OF zi_billhead_hierarchy_hd IN LOCAL MODE
*    ENTITY zi_maintain_ipd_pack UPDATE FIELDS ( matdes CukyField )
*    WITH VALUE #( FOR ls_result IN lt_Result (
*    Matcode = ls_result-Matcode
*    %is_draft = ls_result-%is_draft
*    Matdes = ls_result-Matdes
**    CukyField = 'INR'
*     ) )
*    FAILED DATA(failed)
*    MAPPED data(mapped)
*   .
*    ENDMETHOD.
**********************************************************************
*ENDCLASS.

CLASS lhc_ZI_BILLHEAD_HIERARCHY_HD DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_billhead_hierarchy_hd RESULT result.
    METHODS det_days_calc FOR DETERMINE ON SAVE
      IMPORTING keys FOR zi_billhead_hierarchy_hd~det_days_calc.
    METHODS det_cukyfield FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_billhead_hierarchy_hd~det_cukyfield.

ENDCLASS.

CLASS lhc_ZI_BILLHEAD_HIERARCHY_HD IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD det_days_calc.
*    READ ENTITIES OF zi_billhead_hierarchy_hd IN LOCAL MODE
*  ENTITY zi_billhead_hierarchy_hd  ALL FIELDS WITH
*   CORRESPONDING #( keys )
*  RESULT DATA(billheads)
*   FAILED DATA(ipd_adm_pkg_read_failed).
*
*
*    LOOP AT billheads ASSIGNING FIELD-SYMBOL(<pkg>).
*      <pkg>-Nodaysstay = <pkg>-Vto - <pkg>-Vfrom.
*
*    ENDLOOP.
*
*
*
*
*    MODIFY ENTITIES OF zi_billhead_hierarchy_hd IN LOCAL MODE
*   ENTITY zi_billhead_hierarchy_hd
*
*   UPDATE
*   FIELDS ( Nodaysstay  ) WITH
*     VALUE #( FOR adm_pkg IN billheads (
*
*                   %key = adm_pkg-%key
*
*                    Nodaysstay = <pkg>-Nodaysstay
*
*                %control = VALUE #(
*                    Nodaysstay = if_abap_behv=>mk-on
*
*                  ) ) )
*
*     MAPPED DATA(mapped_resp)
*     FAILED DATA(failed_resp)
*     REPORTED  DATA(reported_resp).
  ENDMETHOD.

  METHOD det_cukyfield.
    DATA: lv_cuky      TYPE c LENGTH 5,
          lv_payername TYPE c LENGTH 50.
    lv_cuky = 'INR'.
    READ ENTITIES OF zi_billhead_hierarchy_hd IN LOCAL MODE
    ENTITY zi_billhead_hierarchy_hd  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(billheads)
    FAILED DATA(ipd_adm_pkg_read_failed).
    LOOP AT billheads INTO DATA(ls_billhead).
      IF ls_billhead-Payeruhid IS NOT INITIAL.
        SELECT SINGLE name FROM zpayer_rate_hd
        WHERE uhid = @ls_billhead-Payeruhid
        AND payer = @ls_billhead-Payercat
        INTO @lv_payername.
      ELSE.
        SELECT SINGLE name FROM zpayer_rate_hd
          WHERE uhid IS INITIAL
          AND payer = @ls_billhead-Payercat
          INTO @lv_payername.
      ENDIF.

    ENDLOOP.

    MODIFY ENTITIES OF zi_billhead_hierarchy_hd IN LOCAL MODE
    ENTITY zi_billhead_hierarchy_hd
    UPDATE
    FIELDS ( CukyField Payername  ) WITH
    VALUE #( FOR adm_pkg IN billheads (

                 %key = adm_pkg-%key

                  CukyField = lv_cuky
                  Payername = lv_payername

              %control = VALUE #(
                  CukyField = if_abap_behv=>mk-on
                  Payername = if_abap_behv=>mk-on

                ) ) )

    MAPPED DATA(mapped_resp)
    FAILED DATA(failed_resp)
    REPORTED  DATA(reported_resp).
  ENDMETHOD.

ENDCLASS.
