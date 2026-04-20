*CLASS lhc_zhims_i_zopd_gs_med DEFINITION INHERITING FROM cl_abap_behavior_handler.

*  PRIVATE SECTION.

*    METHODS mandatory_field_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_zopd_gs_med~mandatory_field_check.

*ENDCLASS.

*CLASS lhc_zhims_i_zopd_gs_med IMPLEMENTATION.

*  METHOD mandatory_field_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zopd_gs_med.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_zopd_gs_med.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
*    ENTITY zhims_i_zopd_gs_med
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zopd_gs_med
*                FROM VALUE #( ( %key = entity-%key  ) )
*                REQUEST permission_request
*                RESULT DATA(permission_result)
*                FAILED DATA(failed_permission_result)
*                REPORTED DATA(reported_permission_result).
*
*      LOOP AT components_permission_request INTO component_permission_request.
*
*        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
*        "So we have to retrieve the information for the current entity
*        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure
*
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zopd_gs_med.
*
*          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
*          "add the value via assigning value to the field of a structure
*
*          CLEAR reported_patient.
*          reported_patient-%tky = entity-%tky.
*          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
*          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
*          DATA(error_lable) = CONV string( '' ).
*          TRY.
*              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_lable = error_name.
*          ENDTRY.
*          reported_patient-%msg = new_message_with_text(
*                                                           severity = if_abap_behv_message=>severity-error
*                                                           text       = |Mandatory field { error_lable } is Empty| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient  TO reported-zhims_i_zopd_gs_med.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.

*ENDCLASS.

CLASS lhc_zhims_i_zgensurgery_pres DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zgensurgery_pres RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zgensurgery_pres RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zgensurgery_pres RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zgensurgery_pres~print RESULT result.
    METHODS  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.


    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zgensurgery_pres~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zgensurgery_pres~system_datetime.
    METHODS fetchprevious_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zgensurgery_pres~fetchprevious_data.
*    METHODS mandatory_field_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_zgensurgery_pres~mandatory_field_check.

    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zgensurgery_pres\_med.

ENDCLASS.

CLASS lhc_zhims_i_zgensurgery_pres IMPLEMENTATION.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'GEN_SURG'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
    ENTITY zhims_i_zgensurgery_pres ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_gen_sur).
    LOOP AT  lt_gen_sur INTO DATA(ls_gen_sur).

      APPEND VALUE #(
    %tky = ls_gen_sur-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print  = COND #( WHEN ls_gen_sur-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'GEN_SURG'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
    IF  requested_authorizations-%update = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

*        IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
*      IF ls_auth-readflag = abap_true.
*        result-%action-Edit =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%action-Edit =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.


    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

    IF requested_authorizations-%action-print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD print.
******************************Left Table
    TYPES: BEGIN OF st_row2,
             reco_y TYPE string,
             reco_n TYPE string,
           END OF st_row2.

    TYPES: BEGIN OF st_row3,
             gena_y TYPE string,
             gena_n TYPE string,
           END OF st_row3.

    TYPES: BEGIN OF st_row4,
             obes_y TYPE string,
             obes_n TYPE string,
           END OF st_row4.

    TYPES: BEGIN OF st_row5,
             emac_y TYPE string,
             emac_n TYPE string,
           END OF st_row5.

    TYPES: BEGIN OF st_row6,
             conv_y TYPE string,
             conv_n TYPE string,
           END OF st_row6.

    TYPES: BEGIN OF st_row7,
             defo_y TYPE string,
             defo_n TYPE string,
           END OF st_row7.

    TYPES: BEGIN OF st_row8,
             consabn TYPE string,
           END OF st_row8.

    TYPES: BEGIN OF st_row9,
             lip_y TYPE string,
             lip_n TYPE string,
           END OF st_row9.

    TYPES: BEGIN OF st_row10,
             oral_y TYPE string,
             oral_n TYPE string,
           END OF st_row10.

    TYPES: BEGIN OF st_row11,
             glan_y TYPE string,
             glan_n TYPE string,
           END OF st_row11.

    TYPES: BEGIN OF st_row12,
             eryt_y TYPE string,
             eryt_n TYPE string,
           END OF st_row12.

    TYPES: BEGIN OF st_row13,
             bled_y TYPE string,
             bled_n TYPE string,
           END OF st_row13.

    TYPES: BEGIN OF st_row14,
             swel_y TYPE string,
             swel_n TYPE string,
           END OF st_row14.

    TYPES: BEGIN OF st_row15,
             ear_others TYPE string,
           END OF st_row15.

    TYPES: BEGIN OF st_row16abn,
             earsabn TYPE string,
           END OF st_row16abn.

    TYPES: BEGIN OF st_row16,
             neckten_y TYPE string,
             neckten_n TYPE string,
           END OF st_row16.

    TYPES: BEGIN OF st_row17,
             mass_y TYPE string,
             mass_n TYPE string,
           END OF st_row17.

    TYPES: BEGIN OF st_row18,
             trach_y TYPE string,
             trach_n TYPE string,
           END OF st_row18.

    TYPES: BEGIN OF st_row19,
             thry_y TYPE string,
             thry_n TYPE string,
           END OF st_row19.

    TYPES: BEGIN OF st_row20,
             nodu_y TYPE string,
             nodu_n TYPE string,
           END OF st_row20.

    TYPES: BEGIN OF st_row21,
             ntends_y TYPE string,
             ntends_n TYPE string,
           END OF st_row21.

    TYPES: BEGIN OF st_row22,
             mov_y TYPE string,
             mov_n TYPE string,
           END OF st_row22.

    TYPES: BEGIN OF st_row23,
             bru_y TYPE string,
             bru_n TYPE string,
           END OF st_row23.

    TYPES: BEGIN OF st_row24,
             neckabn TYPE string,
           END OF st_row24.

    TYPES: BEGIN OF st_row25,
             dist_y TYPE string,
             dist_n TYPE string,
           END OF st_row25.

    TYPES: BEGIN OF st_row26,
             soft_y TYPE string,
             soft_n TYPE string,
           END OF st_row26.

    TYPES: BEGIN OF st_row27,
             amas_y TYPE string,
             amas_n TYPE string,
           END OF st_row27.

    TYPES: BEGIN OF st_row28,
             aten_y TYPE string,
             aten_n TYPE string,
           END OF st_row28.

    TYPES: BEGIN OF st_row29,
             bow_y TYPE string,
             bow_n TYPE string,
           END OF st_row29.

    TYPES: BEGIN OF st_row30,
             orga_y TYPE string,
             orga_n TYPE string,
           END OF st_row30.

    TYPES: BEGIN OF st_row31,
             hern_y TYPE string,
             hern_n TYPE string,
           END OF st_row31.

    TYPES: BEGIN OF st_row32,
             proc_y TYPE string,
             proc_n TYPE string,
           END OF st_row32.

    TYPES: BEGIN OF st_row33,
             haem_y TYPE string,
             haem_n TYPE string,
           END OF st_row33.

    TYPES: BEGIN OF st_row34,
             spas_y TYPE string,
             spas_n TYPE string,
           END OF st_row34.

    TYPES: BEGIN OF st_row35,
             fiss_y TYPE string,
             fiss_n TYPE string,
           END OF st_row35.

    TYPES: BEGIN OF st_row36,
             fist_y TYPE string,
             fist_n TYPE string,
           END OF st_row36.

* RRow2
    TYPES: BEGIN OF st_rrow2,
             conj_y TYPE string,
             conj_n TYPE string,
           END OF st_rrow2.

* RRow3
    TYPES: BEGIN OF st_rrow3,
             ptos_y TYPE string,
             ptos_n TYPE string,
           END OF st_rrow3.

* RRow4
    TYPES: BEGIN OF st_rrow4,
             perr_y TYPE string,
             perr_n TYPE string,
           END OF st_rrow4.


* RRow5
    TYPES: BEGIN OF st_rrow5,
             jaun_y TYPE string,
             jaun_n TYPE string,
           END OF st_rrow5.

* RRow6
    TYPES: BEGIN OF st_rrow6,
             eye_other TYPE string,
           END OF st_rrow6.

    TYPES: BEGIN OF st_rrow7,
             eyeabn TYPE string,
           END OF st_rrow7.



* RRow8
    TYPES: BEGIN OF st_rrow8,
             resp_y TYPE string,
             resp_n TYPE string,
           END OF st_rrow8.

* RRow9
    TYPES: BEGIN OF st_rrow9,
             ausc_y TYPE string,
             ausc_n TYPE string,
           END OF st_rrow9.

* RRow10
    TYPES: BEGIN OF st_rrow10,
             perc_y TYPE string,
             perc_n TYPE string,
           END OF st_rrow10.

* RRow11
    TYPES: BEGIN OF st_rrow11,
             pchst_y TYPE string,
             pchst_n TYPE string,
           END OF st_rrow11.

    TYPES: BEGIN OF st_rrow12,
             respabn TYPE string,
           END OF st_rrow12.



* RRow13
    TYPES: BEGIN OF st_rrow13,
             geni_y TYPE string,
             geni_n TYPE string,
           END OF st_rrow13.

* RRow14
    TYPES: BEGIN OF st_rrow14,
             pros_y TYPE string,
             pros_n TYPE string,
           END OF st_rrow14.

    TYPES: BEGIN OF st_rrow15,
             geniabn TYPE string,
           END OF st_rrow15.

* RRow16
    TYPES: BEGIN OF st_rrow16,
             gait_y TYPE string,
             gait_n TYPE string,
           END OF st_rrow16.

* RRow17
    TYPES: BEGIN OF st_rrow17,
             cyan_y TYPE string,
             cyan_n TYPE string,
           END OF st_rrow17.

* RRow18
    TYPES: BEGIN OF st_rrow18,
             wast_y TYPE string,
             wast_n TYPE string,
           END OF st_rrow18.

* RRow19
    TYPES: BEGIN OF st_rrow19,
             defm_y TYPE string,
             defm_n TYPE string,
           END OF st_rrow19.

* RRow20
    TYPES: BEGIN OF st_rrow20,
             limi_y TYPE string,
             limi_n TYPE string,
           END OF st_rrow20.

    TYPES: BEGIN OF st_rrow21,
             musabn TYPE string,
           END OF st_rrow21.

* RRow22
    TYPES: BEGIN OF st_rrow22,
             insp_y TYPE string,
             insp_n TYPE string,
           END OF st_rrow22.

* RRow23
    TYPES: BEGIN OF st_rrow23,
             ulce_y TYPE string,
             ulce_n TYPE string,
           END OF st_rrow23.

* RRow24
    TYPES: BEGIN OF st_rrow24,
             swll_y TYPE string,
             swll_n TYPE string,
           END OF st_rrow24.

* RRow25
    TYPES: BEGIN OF st_rrow25,
             nail_y TYPE string,
             nail_n TYPE string,
           END OF st_rrow25.

* RRow26
    TYPES: BEGIN OF st_rrow26,
             vari_y TYPE string,
             vari_n TYPE string,
           END OF st_rrow26.

* RRow27
    TYPES: BEGIN OF st_rrow27,
             wond_y TYPE string,
             wond_n TYPE string,
           END OF st_rrow27.

* RRow28
    TYPES: BEGIN OF st_rrow28,
             skin_y TYPE string,
             skin_n TYPE string,
           END OF st_rrow28.

* RRow29
    TYPES: BEGIN OF st_rrow29,
             indu_y TYPE string,
             indu_n TYPE string,
           END OF st_rrow29.

* RRow30
    TYPES: BEGIN OF st_rrow30,
             subc_y TYPE string,
             subc_n TYPE string,
           END OF st_rrow30.

    TYPES: BEGIN OF st_rrow31,
             skinabn TYPE string,
           END OF st_rrow31.



    TYPES: BEGIN OF st_lrow1,
             grow_y TYPE string,
             grow_n TYPE string,
           END OF st_lrow1.

    TYPES: BEGIN OF st_lrow2,
             prten_y TYPE string,
             prten_n TYPE string,
           END OF st_lrow2.

    TYPES: BEGIN OF st_lrow3,
             blod_y TYPE string,
             blod_n TYPE string,
           END OF st_lrow3.

    TYPES: BEGIN OF st_lrow4,
             muco_y TYPE string,
             muco_n TYPE string,
           END OF st_lrow4.

    TYPES: BEGIN OF st_lrow5,
             abdo_others TYPE string,
           END OF st_lrow5.

    TYPES: BEGIN OF st_lrow6,
             abdoabn TYPE string,
           END OF st_lrow6.



    TYPES: BEGIN OF st_srow2,
             inspb_y TYPE string,
             inspb_n TYPE string,
           END OF st_srow2.

    TYPES: BEGIN OF st_srow3,
             symm_y TYPE string,
             symm_n TYPE string,
           END OF st_srow3.

    TYPES: BEGIN OF st_srow4,
             chng_y TYPE string,
             chng_n TYPE string,
           END OF st_srow4.

    TYPES: BEGIN OF st_srow5,
             nipp_y TYPE string,
             nipp_n TYPE string,
           END OF st_srow5.

    TYPES: BEGIN OF st_srow6,
             pbrst_y TYPE string,
             pbrst_n TYPE string,
           END OF st_srow6.

    TYPES: BEGIN OF st_srow7,
             lump_y TYPE string,
             lump_n TYPE string,
           END OF st_srow7.

    TYPES: BEGIN OF st_srow8,
             bten_y TYPE string,
             bten_n TYPE string,
           END OF st_srow8.

    TYPES: BEGIN OF st_srow9,
             brstabn TYPE string,
           END OF st_srow9.

    TYPES: BEGIN OF st_srow10,
             neck_y TYPE string,
             neck_n TYPE string,
           END OF st_srow10.

    TYPES: BEGIN OF st_srow11,
             axil_y TYPE string,
             axil_n TYPE string,
           END OF st_srow11.

    TYPES: BEGIN OF st_srow12,
             groi_y TYPE string,
             groi_n TYPE string,
           END OF st_srow12.

    TYPES: BEGIN OF st_srow13,
             lymphabn TYPE string,
           END OF st_srow13.

    TYPES: BEGIN OF st_med_row,
             medi_name TYPE string,
             route     TYPE string,
             dosage    TYPE string,
             value     TYPE string,
             duration  TYPE string,
             when      TYPE string,
           END OF st_med_row.
    TYPES: BEGIN OF ty_note,
             notetxt   TYPE string,
             notevalue TYPE string,
           END OF ty_note.

    DATA : lt_med_row TYPE TABLE OF st_med_row,
           wa_med_row TYPE st_med_row,
           it_note    TYPE TABLE OF ty_note,
           wa_note    TYPE ty_note.

    TYPES: BEGIN OF st_xml,
             opdbill       TYPE string,
             patname       TYPE string,
             docname       TYPE string,
             billdate      TYPE string,
             patage        TYPE string,
             uhid          TYPE string,
             gender        TYPE string,
             vistdate      TYPE string,
             payername     TYPE string,
             chiefvalue    TYPE string,
             present_his   TYPE string,
             allergy       TYPE string,
             nopain        TYPE string,
             pain          TYPE string,
             pain_score    TYPE string,
             pain_scoretxt TYPE string,
             pain_m_n      TYPE string,
             pain_m_y      TYPE string,
             past_medi     TYPE string,
             family_hist   TYPE string,
             social_hist   TYPE string,
             current_medi  TYPE string,
             bp            TYPE string,
             temp          TYPE string,
             rr            TYPE string,
             pulse         TYPE string,
             rhythm        TYPE string,
             height        TYPE string,
             weight        TYPE string,
             phynote       TYPE string,
             nutrition     TYPE string,
             prognosis     TYPE string,
************************************Left Table**********************************
             row2          TYPE STANDARD TABLE OF st_row2  WITH EMPTY KEY,
             row3          TYPE STANDARD TABLE OF st_row3  WITH EMPTY KEY,
             row4          TYPE STANDARD TABLE OF st_row4  WITH EMPTY KEY,
             row5          TYPE STANDARD TABLE OF st_row5  WITH EMPTY KEY,
             row6          TYPE STANDARD TABLE OF st_row6  WITH EMPTY KEY,
             row7          TYPE STANDARD TABLE OF st_row7  WITH EMPTY KEY,
             row8          TYPE STANDARD TABLE OF st_row8  WITH EMPTY KEY,
             row9          TYPE STANDARD TABLE OF st_row9  WITH EMPTY KEY,
             row10         TYPE STANDARD TABLE OF st_row10 WITH EMPTY KEY,
             row11         TYPE STANDARD TABLE OF st_row11 WITH EMPTY KEY,
             row12         TYPE STANDARD TABLE OF st_row12 WITH EMPTY KEY,
             row13         TYPE STANDARD TABLE OF st_row13 WITH EMPTY KEY,
             row14         TYPE STANDARD TABLE OF st_row14 WITH EMPTY KEY,
             row15         TYPE STANDARD TABLE OF st_row15 WITH EMPTY KEY,
             row16abn      TYPE STANDARD TABLE OF st_row16abn WITH EMPTY KEY,
             row16         TYPE STANDARD TABLE OF st_row16 WITH EMPTY KEY,
             row17         TYPE STANDARD TABLE OF st_row17 WITH EMPTY KEY,
             row18         TYPE STANDARD TABLE OF st_row18 WITH EMPTY KEY,
             row19         TYPE STANDARD TABLE OF st_row19 WITH EMPTY KEY,
             row20         TYPE STANDARD TABLE OF st_row20 WITH EMPTY KEY,
             row21         TYPE STANDARD TABLE OF st_row21 WITH EMPTY KEY,
             row22         TYPE STANDARD TABLE OF st_row22 WITH EMPTY KEY,
             row23         TYPE STANDARD TABLE OF st_row23 WITH EMPTY KEY,
             row24         TYPE STANDARD TABLE OF st_row24 WITH EMPTY KEY,
             row25         TYPE STANDARD TABLE OF st_row25 WITH EMPTY KEY,
             row26         TYPE STANDARD TABLE OF st_row26 WITH EMPTY KEY,
             row27         TYPE STANDARD TABLE OF st_row27 WITH EMPTY KEY,
             row28         TYPE STANDARD TABLE OF st_row28 WITH EMPTY KEY,
             row29         TYPE STANDARD TABLE OF st_row29 WITH EMPTY KEY,
             row30         TYPE STANDARD TABLE OF st_row30 WITH EMPTY KEY,
             row31         TYPE STANDARD TABLE OF st_row31 WITH EMPTY KEY,
             row32         TYPE STANDARD TABLE OF st_row32 WITH EMPTY KEY,
             row33         TYPE STANDARD TABLE OF st_row33 WITH EMPTY KEY,
             row34         TYPE STANDARD TABLE OF st_row34 WITH EMPTY KEY,
             row35         TYPE STANDARD TABLE OF st_row35 WITH EMPTY KEY,
             row36         TYPE STANDARD TABLE OF st_row36 WITH EMPTY KEY,
             lrow1         TYPE STANDARD TABLE OF st_lrow1 WITH DEFAULT KEY,
             lrow2         TYPE STANDARD TABLE OF st_lrow2 WITH DEFAULT KEY,
             lrow3         TYPE STANDARD TABLE OF st_lrow3 WITH DEFAULT KEY,
             lrow4         TYPE STANDARD TABLE OF st_lrow4 WITH DEFAULT KEY,
             lrow5         TYPE STANDARD TABLE OF st_lrow5 WITH DEFAULT KEY,
             lrow6         TYPE STANDARD TABLE OF st_lrow6 WITH DEFAULT KEY,


             rrow2         TYPE STANDARD TABLE OF st_rrow2 WITH EMPTY KEY,
             rrow3         TYPE STANDARD TABLE OF st_rrow3 WITH EMPTY KEY,
             rrow4         TYPE STANDARD TABLE OF st_rrow4 WITH EMPTY KEY,
             rrow5         TYPE STANDARD TABLE OF st_rrow5 WITH EMPTY KEY,
             rrow6         TYPE STANDARD TABLE OF st_rrow6 WITH EMPTY KEY,
             rrow7         TYPE STANDARD TABLE OF st_rrow7 WITH EMPTY KEY,
             rrow8         TYPE STANDARD TABLE OF st_rrow8 WITH EMPTY KEY,
             rrow9         TYPE STANDARD TABLE OF st_rrow9 WITH EMPTY KEY,
             rrow10        TYPE STANDARD TABLE OF st_rrow10 WITH EMPTY KEY,
             rrow11        TYPE STANDARD TABLE OF st_rrow11 WITH EMPTY KEY,
             rrow12        TYPE STANDARD TABLE OF st_rrow12 WITH EMPTY KEY,
             rrow13        TYPE STANDARD TABLE OF st_rrow13 WITH EMPTY KEY,
             rrow14        TYPE STANDARD TABLE OF st_rrow14 WITH EMPTY KEY,
             rrow15        TYPE STANDARD TABLE OF st_rrow15 WITH EMPTY KEY,
             rrow16        TYPE STANDARD TABLE OF st_rrow16 WITH EMPTY KEY,
             rrow17        TYPE STANDARD TABLE OF st_rrow17 WITH EMPTY KEY,
             rrow18        TYPE STANDARD TABLE OF st_rrow18 WITH EMPTY KEY,
             rrow19        TYPE STANDARD TABLE OF st_rrow19 WITH EMPTY KEY,
             rrow20        TYPE STANDARD TABLE OF st_rrow20 WITH EMPTY KEY,
             rrow21        TYPE STANDARD TABLE OF st_rrow21 WITH EMPTY KEY,
             rrow22        TYPE STANDARD TABLE OF st_rrow22 WITH EMPTY KEY,
             rrow23        TYPE STANDARD TABLE OF st_rrow23 WITH EMPTY KEY,
             rrow24        TYPE STANDARD TABLE OF st_rrow24 WITH EMPTY KEY,
             rrow25        TYPE STANDARD TABLE OF st_rrow25 WITH EMPTY KEY,
             rrow26        TYPE STANDARD TABLE OF st_rrow26 WITH EMPTY KEY,
             rrow27        TYPE STANDARD TABLE OF st_rrow27 WITH EMPTY KEY,
             rrow28        TYPE STANDARD TABLE OF st_rrow28 WITH EMPTY KEY,
             rrow29        TYPE STANDARD TABLE OF st_rrow29 WITH EMPTY KEY,
             rrow30        TYPE STANDARD TABLE OF st_rrow30 WITH EMPTY KEY,
             rrow31        TYPE STANDARD TABLE OF st_rrow31 WITH EMPTY KEY,


*             abdoabn       TYPE string,
*             consabn       TYPE string,
*             geniabn       TYPE string,
*             brstabn       TYPE string,
*
*             earsabn       TYPE string,
*             neckabn       TYPE string,
*             eyeabn        TYPE string,
*             respabn       TYPE string,
*             musabn        TYPE string,
*             cardioabn     TYPE string,
*             lymphabn      TYPE string,
             prodiago      TYPE string,
             inv_plan      TYPE string,

             med_row       TYPE STANDARD TABLE OF st_med_row WITH NON-UNIQUE DEFAULT KEY,
             note          TYPE TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             remarks       TYPE string,
             ifoth         TYPE string,
             followdate    TYPE string,
             docname_f     TYPE string,
             degree        TYPE string,
             reg_no        TYPE string,
*             followdate    TYPE string,
             investigation TYPE string,
             main_treat    TYPE string,
             hr_yes        TYPE string,
             hr_no         TYPE string,
             elos          TYPE string,
             curr_date     TYPE string,
             curr_time     TYPE string,
             signature     TYPE xstring,

             srow2         TYPE STANDARD TABLE OF st_srow2 WITH EMPTY KEY,
             srow3         TYPE STANDARD TABLE OF st_srow3 WITH EMPTY KEY,
             srow4         TYPE STANDARD TABLE OF st_srow4 WITH EMPTY KEY,
             srow5         TYPE STANDARD TABLE OF st_srow5 WITH EMPTY KEY,
             srow6         TYPE STANDARD TABLE OF st_srow6 WITH EMPTY KEY,
             srow7         TYPE STANDARD TABLE OF st_srow7 WITH EMPTY KEY,
             srow8         TYPE STANDARD TABLE OF st_srow8 WITH EMPTY KEY,
             srow9         TYPE STANDARD TABLE OF st_srow9 WITH EMPTY KEY,
             srow10        TYPE STANDARD TABLE OF st_srow10 WITH EMPTY KEY,
             srow11        TYPE STANDARD TABLE OF st_srow11 WITH EMPTY KEY,
             srow12        TYPE STANDARD TABLE OF st_srow12 WITH EMPTY KEY,
             srow13        TYPE STANDARD TABLE OF st_srow13 WITH EMPTY KEY,


           END OF st_xml.

    DATA : lt_xml TYPE STANDARD TABLE OF st_xml,
           wa_xml TYPE st_xml.

    DATA: lt_row2     TYPE STANDARD TABLE OF st_row2,
          wa_row2     TYPE st_row2,
          lt_row3     TYPE STANDARD TABLE OF st_row3,
          wa_row3     TYPE st_row3,
          lt_row4     TYPE STANDARD TABLE OF st_row4,
          wa_row4     TYPE st_row4,
          lt_row5     TYPE STANDARD TABLE OF st_row5,
          wa_row5     TYPE st_row5,
          lt_row6     TYPE STANDARD TABLE OF st_row6,
          wa_row6     TYPE st_row6,
          lt_row7     TYPE STANDARD TABLE OF st_row7,
          wa_row7     TYPE st_row7,
          lt_row8     TYPE STANDARD TABLE OF st_row8,
          wa_row8     TYPE st_row8,
          lt_row9     TYPE STANDARD TABLE OF st_row9,
          wa_row9     TYPE st_row9,
          lt_row10    TYPE STANDARD TABLE OF st_row10,
          wa_row10    TYPE st_row10,
          lt_row11    TYPE STANDARD TABLE OF st_row11,
          wa_row11    TYPE st_row11,
          lt_row12    TYPE STANDARD TABLE OF st_row12,
          wa_row12    TYPE st_row12,
          lt_row13    TYPE STANDARD TABLE OF st_row13,
          wa_row13    TYPE st_row13,
          lt_row14    TYPE STANDARD TABLE OF st_row14,
          wa_row14    TYPE st_row14,
          lt_row15    TYPE STANDARD TABLE OF st_row15,
          wa_row15    TYPE st_row15,
          lt_row16abn TYPE STANDARD TABLE OF st_row16abn,
          wa_row16abn TYPE st_row16abn,
          lt_row16    TYPE STANDARD TABLE OF st_row16,
          wa_row16    TYPE st_row16,
          lt_row17    TYPE STANDARD TABLE OF st_row17,
          wa_row17    TYPE st_row17,
          lt_row18    TYPE STANDARD TABLE OF st_row18,
          wa_row18    TYPE st_row18,
          lt_row19    TYPE STANDARD TABLE OF st_row19,
          wa_row19    TYPE st_row19,
          lt_row20    TYPE STANDARD TABLE OF st_row20,
          wa_row20    TYPE st_row20,
          lt_row21    TYPE STANDARD TABLE OF st_row21,
          wa_row21    TYPE st_row21,
          lt_row22    TYPE STANDARD TABLE OF st_row22,
          wa_row22    TYPE st_row22,
          lt_row23    TYPE STANDARD TABLE OF st_row23,
          wa_row23    TYPE st_row23,
          lt_row24    TYPE STANDARD TABLE OF st_row24,
          wa_row24    TYPE st_row24,
          lt_row25    TYPE STANDARD TABLE OF st_row25,
          wa_row25    TYPE st_row25,
          lt_row26    TYPE STANDARD TABLE OF st_row26,
          wa_row26    TYPE st_row26,
          lt_row27    TYPE STANDARD TABLE OF st_row27,
          wa_row27    TYPE st_row27,
          lt_row28    TYPE STANDARD TABLE OF st_row28,
          wa_row28    TYPE st_row28,
          lt_row29    TYPE STANDARD TABLE OF st_row29,
          wa_row29    TYPE st_row29,
          lt_row30    TYPE STANDARD TABLE OF st_row30,
          wa_row30    TYPE st_row30,
          lt_row31    TYPE STANDARD TABLE OF st_row31,
          wa_row31    TYPE st_row31,
          lt_row32    TYPE STANDARD TABLE OF st_row32,
          wa_row32    TYPE st_row32,
          lt_row33    TYPE STANDARD TABLE OF st_row33,
          wa_row33    TYPE st_row33,
          lt_row34    TYPE STANDARD TABLE OF st_row34,
          wa_row34    TYPE st_row34,
          lt_row35    TYPE STANDARD TABLE OF st_row35,
          wa_row35    TYPE st_row35,
          lt_row36    TYPE STANDARD TABLE OF st_row36,
          wa_row36    TYPE st_row36.

    DATA: lt_rrow2  TYPE STANDARD TABLE OF st_rrow2,
          wa_rrow2  TYPE st_rrow2,

          lt_rrow3  TYPE STANDARD TABLE OF st_rrow3,
          wa_rrow3  TYPE st_rrow3,

          lt_rrow4  TYPE STANDARD TABLE OF st_rrow4,
          wa_rrow4  TYPE st_rrow4,

          lt_rrow5  TYPE STANDARD TABLE OF st_rrow5,
          wa_rrow5  TYPE st_rrow5,

          lt_rrow6  TYPE STANDARD TABLE OF st_rrow6,
          wa_rrow6  TYPE st_rrow6,

          lt_rrow7  TYPE STANDARD TABLE OF st_rrow7,
          wa_rrow7  TYPE st_rrow7,

          lt_rrow8  TYPE STANDARD TABLE OF st_rrow8,
          wa_rrow8  TYPE st_rrow8,

          lt_rrow9  TYPE STANDARD TABLE OF st_rrow9,
          wa_rrow9  TYPE st_rrow9,

          lt_rrow10 TYPE STANDARD TABLE OF st_rrow10,
          wa_rrow10 TYPE st_rrow10,

          lt_rrow11 TYPE STANDARD TABLE OF st_rrow11,
          wa_rrow11 TYPE st_rrow11,

          lt_rrow12 TYPE STANDARD TABLE OF st_rrow12,
          wa_rrow12 TYPE st_rrow12,

          lt_rrow13 TYPE STANDARD TABLE OF st_rrow13,
          wa_rrow13 TYPE st_rrow13,

          lt_rrow14 TYPE STANDARD TABLE OF st_rrow14,
          wa_rrow14 TYPE st_rrow14,

          lt_rrow15 TYPE STANDARD TABLE OF st_rrow15,
          wa_rrow15 TYPE st_rrow15,

          lt_rrow16 TYPE STANDARD TABLE OF st_rrow16,
          wa_rrow16 TYPE st_rrow16,

          lt_rrow17 TYPE STANDARD TABLE OF st_rrow17,
          wa_rrow17 TYPE st_rrow17,

          lt_rrow18 TYPE STANDARD TABLE OF st_rrow18,
          wa_rrow18 TYPE st_rrow18,

          lt_rrow19 TYPE STANDARD TABLE OF st_rrow19,
          wa_rrow19 TYPE st_rrow19,

          lt_rrow20 TYPE STANDARD TABLE OF st_rrow20,
          wa_rrow20 TYPE st_rrow20,

          lt_rrow21 TYPE STANDARD TABLE OF st_rrow21,
          wa_rrow21 TYPE st_rrow21,

          lt_rrow22 TYPE STANDARD TABLE OF st_rrow22,
          wa_rrow22 TYPE st_rrow22,

          lt_rrow23 TYPE STANDARD TABLE OF st_rrow23,
          wa_rrow23 TYPE st_rrow23,

          lt_rrow24 TYPE STANDARD TABLE OF st_rrow24,
          wa_rrow24 TYPE st_rrow24,

          lt_rrow25 TYPE STANDARD TABLE OF st_rrow25,
          wa_rrow25 TYPE st_rrow25,

          lt_rrow26 TYPE STANDARD TABLE OF st_rrow26,
          wa_rrow26 TYPE st_rrow26,

          lt_rrow27 TYPE STANDARD TABLE OF st_rrow27,
          wa_rrow27 TYPE st_rrow27,

          lt_rrow28 TYPE STANDARD TABLE OF st_rrow28,
          wa_rrow28 TYPE st_rrow28,

          lt_rrow29 TYPE STANDARD TABLE OF st_rrow29,
          wa_rrow29 TYPE st_rrow29,

          lt_rrow30 TYPE STANDARD TABLE OF st_rrow30,
          wa_rrow30 TYPE st_rrow30,

          lt_rrow31 TYPE STANDARD TABLE OF st_rrow31,
          wa_rrow31 TYPE st_rrow31.

*

    DATA: lt_lrow1 TYPE STANDARD TABLE OF st_lrow1,
          wa_lrow1 TYPE st_lrow1,

          lt_lrow2 TYPE STANDARD TABLE OF st_lrow2,
          wa_lrow2 TYPE st_lrow2,

          lt_lrow3 TYPE STANDARD TABLE OF st_lrow3,
          wa_lrow3 TYPE st_lrow3,

          lt_lrow4 TYPE STANDARD TABLE OF st_lrow4,
          wa_lrow4 TYPE st_lrow4,

          lt_lrow5 TYPE STANDARD TABLE OF st_lrow5,
          wa_lrow5 TYPE st_lrow5,

          lt_lrow6 TYPE STANDARD TABLE OF st_lrow6,
          wa_lrow6 TYPE st_lrow6.

    DATA: lt_srow2  TYPE STANDARD TABLE OF st_srow2,
          wa_srow2  TYPE st_srow2,

          lt_srow3  TYPE STANDARD TABLE OF st_srow3,
          wa_srow3  TYPE st_srow3,

          lt_srow4  TYPE STANDARD TABLE OF st_srow4,
          wa_srow4  TYPE st_srow4,

          lt_srow5  TYPE STANDARD TABLE OF st_srow5,
          wa_srow5  TYPE st_srow5,

          lt_srow6  TYPE STANDARD TABLE OF st_srow6,
          wa_srow6  TYPE st_srow6,

          lt_srow7  TYPE STANDARD TABLE OF st_srow7,
          wa_srow7  TYPE st_srow7,

          lt_srow8  TYPE STANDARD TABLE OF st_srow8,
          wa_srow8  TYPE st_srow8,

          lt_srow9  TYPE STANDARD TABLE OF st_srow9,
          wa_srow9  TYPE st_srow9,

          lt_srow10 TYPE STANDARD TABLE OF st_srow10,
          wa_srow10 TYPE st_srow10,

          lt_srow11 TYPE STANDARD TABLE OF st_srow11,
          wa_srow11 TYPE st_srow11,

          lt_srow12 TYPE STANDARD TABLE OF st_srow12,
          wa_srow12 TYPE st_srow12,

          lt_srow13 TYPE STANDARD TABLE OF st_srow13,
          wa_srow13 TYPE st_srow13.



    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
    DATA: lv_cdate TYPE datum .

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
    ENTITY zhims_i_zgensurgery_pres
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_presc_surgery).

    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
    ENTITY zhims_i_zgensurgery_pres BY \_med ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_med).

    LOOP AT it_presc_surgery ASSIGNING FIELD-SYMBOL(<fs_presc_surgery_pdf>).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @<fs_presc_surgery_pdf>-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_presc_surgery_pdf>-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @<fs_presc_surgery_pdf>-opdbill AND doctorid = @<fs_presc_surgery_pdf>-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
       WHERE customerid EQ @<fs_presc_surgery_pdf>-patientid
       INTO  @DATA(ls_patreg).
      DATA(obj_class) = NEW zdate_to_age(  ).
      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = ls_patreg-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.
      SHIFT ls_patreg-zage LEFT DELETING LEADING '0'.
      IF ls_patreg-zdob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE ls_patreg-zage ls_patreg-zage_unit INTO wa_xml-patage SEPARATED BY space.
      ENDIF.
      CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO wa_xml-patname SEPARATED BY space.
      wa_xml-opdbill        = <fs_presc_surgery_pdf>-opdbill.
*      wa_xml-patname        = ls_payer-pat_name.
      wa_xml-docname        = ls_clinic-docname.
      wa_xml-billdate       = ls_payer-zdate.
      wa_xml-uhid           = <fs_presc_surgery_pdf>-patientid.
      wa_xml-gender         = ls_patreg-zgender.
      wa_xml-vistdate       = ls_clinic-book_date.
      wa_xml-payername      = ls_payer-payername.
      wa_xml-chiefvalue     =  <fs_presc_surgery_pdf>-chiefcomp.
      wa_xml-present_his    = <fs_presc_surgery_pdf>-histprestillness.
      wa_xml-allergy    = <fs_presc_surgery_pdf>-allergy.

      IF <fs_presc_surgery_pdf>-painscreening = 'PAIN'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_surgery_pdf>-painscore.

*******************************************************
***  Added Code by Avik (25.03.2026)
      elsEIF <fs_presc_surgery_pdf>-painscreening = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_surgery_pdf>-painscore.
      ELSEIF <fs_presc_surgery_pdf>-painscreening = 'NO'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ELSEIF <fs_presc_surgery_pdf>-painscreening = 'NO PAIN'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ENDIF.
*******************************************************
***  Added Code by Avik (25.03.2026)

      IF <fs_presc_surgery_pdf>-painmanage = 'YES'.
        wa_xml-pain_m_n      = '0'.
        wa_xml-pain_m_y      = '1'.
      ELSEIF <fs_presc_surgery_pdf>-painmanage = 'NO'.
        wa_xml-pain_m_n      = '1'.
        wa_xml-pain_m_y      = '0'.
      ENDIF.

      wa_xml-past_medi = <fs_presc_surgery_pdf>-medhist.
      wa_xml-family_hist = <fs_presc_surgery_pdf>-famhist.
      wa_xml-social_hist = <fs_presc_surgery_pdf>-sochist.
      wa_xml-current_medi = <fs_presc_surgery_pdf>-currmed.
      wa_xml-bp       = <fs_presc_surgery_pdf>-phybp.
      wa_xml-temp    = <fs_presc_surgery_pdf>-phytemp.
      wa_xml-rr      = <fs_presc_surgery_pdf>-phyresp.
      wa_xml-pulse   = <fs_presc_surgery_pdf>-phypulse.
      wa_xml-weight   = <fs_presc_surgery_pdf>-phyheight.
      wa_xml-height   = <fs_presc_surgery_pdf>-phyweight.
      wa_xml-rhythm   = <fs_presc_surgery_pdf>-phyrhythm.
      wa_xml-phynote  = <fs_presc_surgery_pdf>-phynote.
      wa_xml-nutrition = <fs_presc_surgery_pdf>-nutrition.
      wa_xml-prognosis = <fs_presc_surgery_pdf>-prognosis.

      IF <fs_presc_surgery_pdf>-vitalsign = 'YES'.
        wa_row2-reco_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-vitalsign = 'NO'.
        wa_row2-reco_n = 'NO'.
      ENDIF.
      IF <fs_presc_surgery_pdf>-genapp = 'YES'.
        wa_row3-gena_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-genapp = 'NO'.
        wa_row3-gena_n = 'NO'.
      ENDIF.
      IF <fs_presc_surgery_pdf>-obesity = 'YES'.
        wa_row4-obes_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-obesity = 'NO'.
        wa_row4-obes_n = 'NO'.
      ENDIF.
      IF <fs_presc_surgery_pdf>-emaciation = 'YES'.
        wa_row5-emac_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-emaciation = 'NO'.
        wa_row5-emac_n = 'NO'.
      ENDIF.
      IF <fs_presc_surgery_pdf>-conversant = 'YES'.
        wa_row6-conv_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-conversant = 'NO'.
        wa_row6-conv_n = 'NO'.
      ENDIF.
      IF <fs_presc_surgery_pdf>-deformities = 'YES'.
        wa_row7-defo_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-deformities = 'NO'.
        wa_row7-defo_n = 'NO'.
      ENDIF.

      wa_row8-consabn = <fs_presc_surgery_pdf>-abfconstitutional.


      IF <fs_presc_surgery_pdf>-ltgn = 'YES'.
        wa_row9-lip_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-ltgn = 'NO'.
        wa_row9-lip_n = 'NO'.
      ENDIF.
      IF <fs_presc_surgery_pdf>-oralmucosa = 'YES'.
        wa_row10-oral_y = 'YES'.
      ELSEIF <fs_presc_surgery_pdf>-oralmucosa = 'NO'.
        wa_row10-oral_n = 'NO'.
      ENDIF.

      IF <fs_presc_surgery_pdf>-salglands         = 'YES'.wa_row11-glan_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-salglands = 'NO'.wa_row11-glan_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-pharyngealerythema = 'YES'.wa_row12-eryt_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-pharyngealerythema = 'NO'.wa_row12-eryt_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-bleeding          = 'YES'.wa_row13-bled_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-bleeding = 'NO'.wa_row13-bled_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-swellingenmt      = 'YES'.wa_row14-swel_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-swellingenmt = 'NO'.wa_row14-swel_n = 'NO'.ENDIF.
      wa_row15-ear_others = <fs_presc_surgery_pdf>-othersenmt.
      wa_row16abn-earsabn = <fs_presc_surgery_pdf>-abfenmt.
      IF <fs_presc_surgery_pdf>-tender            = 'YES'.wa_row16-neckten_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-tender = 'NO'.wa_row16-neckten_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-masses            = 'YES'.wa_row17-mass_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-masses = 'NO'.wa_row17-mass_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-trachialshift     = 'YES'.wa_row18-trach_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-trachialshift = 'NO'.wa_row18-trach_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-thyroid           = 'YES'.wa_row19-thry_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-thyroid = 'NO'.wa_row19-thry_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-nodules           = 'YES'.wa_row20-nodu_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-nodules = 'NO'.wa_row20-nodu_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-tendernessn       = 'YES'.wa_row21-ntends_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-tendernessn = 'NO'.wa_row21-ntends_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-deglutition       = 'YES'.wa_row22-mov_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-deglutition = 'NO'.wa_row22-mov_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-bruits            = 'YES'.wa_row23-bru_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-bruits = 'NO'.wa_row23-bru_n = 'NO'.ENDIF.
      wa_row24-neckabn = <fs_presc_surgery_pdf>-abfneck.

      IF <fs_presc_surgery_pdf>-distension        = 'YES'.wa_row25-dist_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-distension = 'NO'.wa_row25-dist_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-soft              = 'YES'.wa_row26-soft_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-soft = 'NO'.wa_row26-soft_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-mass              = 'YES'.wa_row27-amas_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-mass = 'NO'.wa_row27-amas_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-tendernessa1      = 'YES'.wa_row28-aten_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-tendernessa1  = 'NO'.wa_row28-aten_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-bowelsounds       = 'YES'.wa_row29-bow_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-bowelsounds  = 'NO'.wa_row29-bow_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-organomegaly      = 'YES'.wa_row30-orga_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-organomegaly  = 'NO'.wa_row30-orga_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-hernia            = 'YES'.wa_row31-hern_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-hernia        = 'NO'.wa_row31-hern_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-prproctoscopy     = 'YES'.wa_row32-proc_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-prproctoscopy = 'NO'.wa_row32-proc_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-haemmorrhoids     = 'YES'.wa_row33-haem_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-haemmorrhoids = 'NO'.wa_row33-haem_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-spasm             = 'YES'.wa_row34-spas_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-spasm         = 'NO'.wa_row34-spas_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-fissure           = 'YES'.wa_row35-fiss_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-fissure       = 'NO'.wa_row35-fiss_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-fistula           = 'YES'.wa_row36-fist_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-fistula       = 'NO'.wa_row36-fist_n = 'NO'.ENDIF.




      APPEND wa_row2  TO  lt_row2.  MOVE-CORRESPONDING lt_row2    TO wa_xml-row2.
      APPEND wa_row3  TO  lt_row3.  MOVE-CORRESPONDING lt_row3    TO wa_xml-row3.
      APPEND wa_row4  TO  lt_row4.  MOVE-CORRESPONDING lt_row4    TO wa_xml-row4.
      APPEND wa_row5  TO  lt_row5.  MOVE-CORRESPONDING lt_row5    TO wa_xml-row5.
      APPEND wa_row6  TO  lt_row6.  MOVE-CORRESPONDING lt_row6    TO wa_xml-row6.
      APPEND wa_row7  TO  lt_row7.  MOVE-CORRESPONDING lt_row7    TO wa_xml-row7.
      APPEND wa_row8  TO  lt_row8.  MOVE-CORRESPONDING lt_row8    TO wa_xml-row8.
      APPEND wa_row9  TO  lt_row9.  MOVE-CORRESPONDING lt_row9    TO wa_xml-row9.
      APPEND wa_row10  TO  lt_row10.  MOVE-CORRESPONDING lt_row10    TO wa_xml-row10.
      APPEND wa_row11  TO  lt_row11.  MOVE-CORRESPONDING lt_row11    TO wa_xml-row11.
      APPEND wa_row12  TO  lt_row12.  MOVE-CORRESPONDING lt_row12    TO wa_xml-row12.
      APPEND wa_row13  TO  lt_row13.  MOVE-CORRESPONDING lt_row13    TO wa_xml-row13.
      APPEND wa_row14  TO  lt_row14.  MOVE-CORRESPONDING lt_row14    TO wa_xml-row14.
      APPEND wa_row15  TO  lt_row15.  MOVE-CORRESPONDING lt_row15    TO wa_xml-row15.
      APPEND wa_row16abn  TO  lt_row16abn.  MOVE-CORRESPONDING lt_row16abn    TO wa_xml-row16abn.
      APPEND wa_row16  TO  lt_row16.  MOVE-CORRESPONDING lt_row16    TO wa_xml-row16.
      APPEND wa_row17  TO  lt_row17.  MOVE-CORRESPONDING lt_row17    TO wa_xml-row17.
      APPEND wa_row18  TO  lt_row18.  MOVE-CORRESPONDING lt_row18    TO wa_xml-row18.
      APPEND wa_row19  TO  lt_row19.  MOVE-CORRESPONDING lt_row19    TO wa_xml-row19.
      APPEND wa_row20  TO  lt_row20.  MOVE-CORRESPONDING lt_row20    TO wa_xml-row20.
      APPEND wa_row21  TO  lt_row21.  MOVE-CORRESPONDING lt_row21    TO wa_xml-row21.
      APPEND wa_row22  TO  lt_row22.  MOVE-CORRESPONDING lt_row22    TO wa_xml-row22.
      APPEND wa_row23  TO  lt_row23.  MOVE-CORRESPONDING lt_row23    TO wa_xml-row23.
      APPEND wa_row24  TO  lt_row24.  MOVE-CORRESPONDING lt_row24    TO wa_xml-row24.
      APPEND wa_row25  TO  lt_row25.  MOVE-CORRESPONDING lt_row25    TO wa_xml-row25.
      APPEND wa_row26  TO  lt_row26.  MOVE-CORRESPONDING lt_row26    TO wa_xml-row26.
      APPEND wa_row27  TO  lt_row27.  MOVE-CORRESPONDING lt_row27    TO wa_xml-row27.
      APPEND wa_row28  TO  lt_row28.  MOVE-CORRESPONDING lt_row28    TO wa_xml-row28.
      APPEND wa_row29  TO  lt_row29.  MOVE-CORRESPONDING lt_row29    TO wa_xml-row29.
      APPEND wa_row30  TO  lt_row30.  MOVE-CORRESPONDING lt_row30    TO wa_xml-row30.
      APPEND wa_row31  TO  lt_row31.  MOVE-CORRESPONDING lt_row31    TO wa_xml-row31.
      APPEND wa_row32  TO  lt_row32.  MOVE-CORRESPONDING lt_row32    TO wa_xml-row32.
      APPEND wa_row33  TO  lt_row33.  MOVE-CORRESPONDING lt_row33    TO wa_xml-row33.
      APPEND wa_row34  TO  lt_row34.  MOVE-CORRESPONDING lt_row34    TO wa_xml-row34.
      APPEND wa_row35  TO  lt_row35.  MOVE-CORRESPONDING lt_row35    TO wa_xml-row35.
      APPEND wa_row36  TO  lt_row36.  MOVE-CORRESPONDING lt_row36    TO wa_xml-row36.

      IF <fs_presc_surgery_pdf>-pinkconjun        = 'YES'.wa_rrow2-conj_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-pinkconjun       = 'NO'.wa_rrow2-conj_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-ptosisabsent      = 'YES'.wa_rrow3-ptos_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-ptosisabsent     = 'NO'.wa_rrow3-ptos_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-perrla            = 'YES'.wa_rrow4-perr_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-perrla           = 'NO'.wa_rrow4-perr_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-jaundice          = 'YES'.wa_rrow5-jaun_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-jaundice         = 'NO'.wa_rrow5-jaun_n = 'NO'.ENDIF.
      wa_rrow6-eye_other = <fs_presc_surgery_pdf>-otherseyes.
      wa_rrow7-eyeabn = <fs_presc_surgery_pdf>-abfeyes.

      IF <fs_presc_surgery_pdf>-respiratoryeffort = 'YES'.wa_rrow8-resp_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-respiratoryeffort = 'NO'.wa_rrow8-resp_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-causcultation     = 'YES'.wa_rrow9-ausc_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-causcultation     = 'NO'.wa_rrow9-ausc_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-cpercussion       = 'YES'.wa_rrow10-perc_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-cpercussion      = 'NO'.wa_rrow10-perc_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-palpationchest    = 'YES'.wa_rrow11-pchst_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-palpationchest  = 'NO'.wa_rrow11-pchst_n = 'NO'.ENDIF.
      wa_rrow12-respabn = <fs_presc_surgery_pdf>-abfrespiratory.

      IF <fs_presc_surgery_pdf>-genitaliaabn      = 'YES'.wa_rrow13-geni_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-genitaliaabn = 'NO'.wa_rrow13-geni_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-prostrateenlarged = 'YES'.wa_rrow14-pros_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-prostrateenlarged = 'NO'.wa_rrow14-pros_n = 'NO'.ENDIF.
      wa_rrow15-geniabn = <fs_presc_surgery_pdf>-abfgenitourinary.

      IF <fs_presc_surgery_pdf>-abnormalgait    = 'YES'.wa_rrow16-gait_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-abnormalgait    = 'NO'.wa_rrow16-gait_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-digitalcyanosis = 'YES'.wa_rrow17-cyan_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-digitalcyanosis = 'NO'.wa_rrow17-cyan_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-wastingmuscle   = 'YES'.wa_rrow18-wast_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-wastingmuscle   = 'NO'.wa_rrow18-wast_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-deformity       = 'YES'.wa_rrow19-defm_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-deformity       = 'NO'.wa_rrow19-defm_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-limitmove       = 'YES'.wa_rrow20-limi_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-limitmove       = 'NO'.wa_rrow20-limi_n = 'NO'.ENDIF.
      wa_rrow21-musabn = <fs_presc_surgery_pdf>-abfmusculoskeletal.

      IF <fs_presc_surgery_pdf>-insskin            = 'YES'.wa_rrow22-insp_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-insskin                 = 'NO'.wa_rrow22-insp_y = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-ulcers             = 'YES'.wa_rrow23-ulce_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-ulcers                   = 'NO'.wa_rrow23-ulce_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-swellings          = 'YES'.wa_rrow24-swll_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-swellings                = 'NO'.wa_rrow24-swll_y = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-naildeformity      = 'YES'.wa_rrow25-nail_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-naildeformity           = 'NO'.wa_rrow25-nail_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-varicoseveins      = 'YES'.wa_rrow26-vari_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-varicoseveins           = 'NO'.wa_rrow26-vari_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-wounds             = 'YES'.wa_rrow27-wond_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-wounds                   = 'NO'.wa_rrow27-wond_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-skinpalpation      = 'YES'.wa_rrow28-skin_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-skinpalpation           = 'NO'.wa_rrow28-skin_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-induration         = 'YES'.wa_rrow29-indu_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-induration               = 'NO'.wa_rrow29-indu_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-subcutaneousnodules = 'YES'.wa_rrow30-subc_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-subcutaneousnodules     = 'NO'.wa_rrow30-subc_n = 'NO'.ENDIF.
      wa_rrow31-skinabn = <fs_presc_surgery_pdf>-abfskin.

      APPEND wa_rrow2  TO  lt_rrow2 .  MOVE-CORRESPONDING lt_rrow2    TO wa_xml-rrow2 .
      APPEND wa_rrow3  TO  lt_rrow3 .  MOVE-CORRESPONDING lt_rrow3    TO wa_xml-rrow3 .
      APPEND wa_rrow4  TO  lt_rrow4 .  MOVE-CORRESPONDING lt_rrow4    TO wa_xml-rrow4 .
      APPEND wa_rrow5  TO  lt_rrow5 .  MOVE-CORRESPONDING lt_rrow5    TO wa_xml-rrow5 .
      APPEND wa_rrow6  TO  lt_rrow6 .  MOVE-CORRESPONDING lt_rrow6    TO wa_xml-rrow6 .
      APPEND wa_rrow7  TO  lt_rrow7 .  MOVE-CORRESPONDING lt_rrow7    TO wa_xml-rrow7 .
      APPEND wa_rrow8  TO  lt_rrow8 .  MOVE-CORRESPONDING lt_rrow8    TO wa_xml-rrow8 .
      APPEND wa_rrow9  TO  lt_rrow9 .  MOVE-CORRESPONDING lt_rrow9    TO wa_xml-rrow9 .
      APPEND wa_rrow10 TO  lt_rrow10.  MOVE-CORRESPONDING lt_rrow10   TO wa_xml-rrow10.
      APPEND wa_rrow11 TO  lt_rrow11.  MOVE-CORRESPONDING lt_rrow11   TO wa_xml-rrow11.
      APPEND wa_rrow12 TO  lt_rrow12.  MOVE-CORRESPONDING lt_rrow12   TO wa_xml-rrow12.
      APPEND wa_rrow13 TO  lt_rrow13.  MOVE-CORRESPONDING lt_rrow13   TO wa_xml-rrow13.
      APPEND wa_rrow14 TO  lt_rrow14.  MOVE-CORRESPONDING lt_rrow14   TO wa_xml-rrow14.
      APPEND wa_rrow15 TO  lt_rrow15.  MOVE-CORRESPONDING lt_rrow15   TO wa_xml-rrow15.
      APPEND wa_rrow16 TO  lt_rrow16.  MOVE-CORRESPONDING lt_rrow16   TO wa_xml-rrow16.
      APPEND wa_rrow17 TO  lt_rrow17.  MOVE-CORRESPONDING lt_rrow17   TO wa_xml-rrow17.
      APPEND wa_rrow18 TO  lt_rrow18.  MOVE-CORRESPONDING lt_rrow18   TO wa_xml-rrow18.
      APPEND wa_rrow19 TO  lt_rrow19.  MOVE-CORRESPONDING lt_rrow19   TO wa_xml-rrow19.
      APPEND wa_rrow20 TO  lt_rrow20.  MOVE-CORRESPONDING lt_rrow20   TO wa_xml-rrow20.
      APPEND wa_rrow21 TO  lt_rrow21.  MOVE-CORRESPONDING lt_rrow21   TO wa_xml-rrow21.
      APPEND wa_rrow22 TO  lt_rrow22.  MOVE-CORRESPONDING lt_rrow22   TO wa_xml-rrow22.
      APPEND wa_rrow23 TO  lt_rrow23.  MOVE-CORRESPONDING lt_rrow23   TO wa_xml-rrow23.
      APPEND wa_rrow24 TO  lt_rrow24.  MOVE-CORRESPONDING lt_rrow24   TO wa_xml-rrow24.
      APPEND wa_rrow25 TO  lt_rrow25.  MOVE-CORRESPONDING lt_rrow25   TO wa_xml-rrow25.
      APPEND wa_rrow26 TO  lt_rrow26.  MOVE-CORRESPONDING lt_rrow26   TO wa_xml-rrow26.
      APPEND wa_rrow27 TO  lt_rrow27.  MOVE-CORRESPONDING lt_rrow27   TO wa_xml-rrow27.
      APPEND wa_rrow28 TO  lt_rrow28.  MOVE-CORRESPONDING lt_rrow28   TO wa_xml-rrow28.
      APPEND wa_rrow29 TO  lt_rrow29.  MOVE-CORRESPONDING lt_rrow29   TO wa_xml-rrow29.
      APPEND wa_rrow30 TO  lt_rrow30.  MOVE-CORRESPONDING lt_rrow30   TO wa_xml-rrow30.
      APPEND wa_rrow31 TO  lt_rrow31.  MOVE-CORRESPONDING lt_rrow31   TO wa_xml-rrow31.

      IF <fs_presc_surgery_pdf>-growth          = 'YES'.wa_lrow1-grow_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-growth              = 'NO'.wa_lrow1-grow_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-tendernessa2    = 'YES'.wa_lrow2-prten_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-tendernessa2       = 'NO'.wa_lrow2-prten_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-blood           = 'YES'.wa_lrow3-blod_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-blood               = 'NO'.wa_lrow3-blod_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-mucous          = 'YES'.wa_lrow4-muco_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-mucous              = 'NO'.wa_lrow4-muco_n = 'NO'.ENDIF.
      wa_lrow5-abdo_others = <fs_presc_surgery_pdf>-otherabdomen.
      wa_lrow6-abdoabn = <fs_presc_surgery_pdf>-abfabdomen.

      APPEND wa_lrow1  TO  lt_lrow1 .  MOVE-CORRESPONDING lt_lrow1    TO wa_xml-lrow1 .
      APPEND wa_lrow2  TO  lt_lrow2 .  MOVE-CORRESPONDING lt_lrow2    TO wa_xml-lrow2 .
      APPEND wa_lrow3  TO  lt_lrow3 .  MOVE-CORRESPONDING lt_lrow3    TO wa_xml-lrow3 .
      APPEND wa_lrow4  TO  lt_lrow4 .  MOVE-CORRESPONDING lt_lrow4    TO wa_xml-lrow4 .
      APPEND wa_lrow5  TO  lt_lrow5 .  MOVE-CORRESPONDING lt_lrow5    TO wa_xml-lrow5 .
      APPEND wa_lrow6  TO  lt_lrow6 .  MOVE-CORRESPONDING lt_lrow6    TO wa_xml-lrow6 .


      IF <fs_presc_surgery_pdf>-insbreast        = 'YES'.wa_srow2-inspb_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-insbreast        = 'NO'.wa_srow2-inspb_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-symmetry         = 'YES'.wa_srow3-symm_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-symmetry          = 'NO'.wa_srow3-symm_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-skinchanges     = 'YES'.wa_srow4-chng_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-skinchanges      = 'NO'.wa_srow4-chng_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-nippledisc      = 'YES'.wa_srow5-nipp_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-nippledisc       = 'NO'.wa_srow5-nipp_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-palpationbreast = 'YES'.wa_srow6-pbrst_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-palpationbreast  = 'NO'.wa_srow6-pbrst_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-breastlump      = 'YES'.wa_srow7-lump_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-breastlump       = 'NO'.wa_srow7-lump_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-tendernessb      = 'YES'.wa_srow8-bten_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-tendernessb       = 'NO'.wa_srow8-bten_n = 'NO'.ENDIF.
      wa_srow9-brstabn = <fs_presc_surgery_pdf>-abfbreast.

      IF <fs_presc_surgery_pdf>-neck     = 'YES'.wa_srow10-neck_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-neck    = 'NO'.wa_srow10-neck_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-axillae  = 'YES'.wa_srow11-axil_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-axillae = 'NO'.wa_srow11-axil_n = 'NO'.ENDIF.
      IF <fs_presc_surgery_pdf>-groin    = 'YES'.wa_srow12-groi_y = 'YES'.ELSEIF <fs_presc_surgery_pdf>-groin   = 'NO'.wa_srow12-groi_n = 'NO'.ENDIF.
      wa_srow13-lymphabn = <fs_presc_surgery_pdf>-abflymphatic.

      APPEND wa_srow2   TO  lt_srow2  .  MOVE-CORRESPONDING lt_srow2     TO wa_xml-srow2 .
      APPEND wa_srow3   TO  lt_srow3  .  MOVE-CORRESPONDING lt_srow3     TO wa_xml-srow3 .
      APPEND wa_srow4   TO  lt_srow4  .  MOVE-CORRESPONDING lt_srow4     TO wa_xml-srow4 .
      APPEND wa_srow5   TO  lt_srow5  .  MOVE-CORRESPONDING lt_srow5     TO wa_xml-srow5 .
      APPEND wa_srow6   TO  lt_srow6  .  MOVE-CORRESPONDING lt_srow6     TO wa_xml-srow6 .
      APPEND wa_srow7   TO  lt_srow7  .  MOVE-CORRESPONDING lt_srow7     TO wa_xml-srow7 .
      APPEND wa_srow8   TO  lt_srow8  .  MOVE-CORRESPONDING lt_srow8     TO wa_xml-srow8 .
      APPEND wa_srow9   TO  lt_srow9  .  MOVE-CORRESPONDING lt_srow9     TO wa_xml-srow9 .
      APPEND wa_srow10  TO  lt_srow10 .  MOVE-CORRESPONDING lt_srow10    TO wa_xml-srow10.
      APPEND wa_srow11  TO  lt_srow11 .  MOVE-CORRESPONDING lt_srow11    TO wa_xml-srow11.
      APPEND wa_srow12  TO  lt_srow12 .  MOVE-CORRESPONDING lt_srow12    TO wa_xml-srow12.
      APPEND wa_srow13  TO  lt_srow13 .  MOVE-CORRESPONDING lt_srow13    TO wa_xml-srow13.



*      wa_xml-abdoabn      = <fs_presc_surgery_pdf>-Abfabdomen.
*      wa_xml-consabn      = <fs_presc_surgery_pdf>-Abfconstitutional.
*      wa_xml-geniabn      = <fs_presc_surgery_pdf>-Abfgenitourinary.
*      wa_xml-brstabn      = <fs_presc_surgery_pdf>-Abfbreast.
*      wa_xml-brstabn      = <fs_presc_surgery_pdf>-Abfbreast.
*      wa_xml-cardioabn      = <fs_presc_surgery_pdf>-Abfskin.
*
*      wa_xml-earsabn      = <fs_presc_surgery_pdf>-Abfenmt.
*      wa_xml-neckabn      = <fs_presc_surgery_pdf>-Abfneck.
*      wa_xml-eyeabn       = <fs_presc_surgery_pdf>-abfeyes.
*      wa_xml-respabn      = <fs_presc_surgery_pdf>-Abfrespiratory.
*      wa_xml-musabn       = <fs_presc_surgery_pdf>-Abfmusculoskeletal.
*      wa_xml-lymphabn     = <fs_presc_surgery_pdf>-Abflymphatic.
      wa_xml-prodiago     = <fs_presc_surgery_pdf>-diagnosis.
      wa_xml-inv_plan     = <fs_presc_surgery_pdf>-investigation.
      wa_xml-main_treat   = <fs_presc_surgery_pdf>-medadvice.
      IF <fs_presc_surgery_pdf>-hospitalization = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = <fs_presc_surgery_pdf>-elos.
      ELSEIF <fs_presc_surgery_pdf>-hospitalization = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-curr_date    = sys_date.
      wa_xml-curr_time    = systime_local.
      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid EQ @<fs_presc_surgery_pdf>-zcreatedby INTO @wa_xml-signature.


    ENDLOOP.

*** Start of Change SAPEX
    wa_xml-allergy = <fs_presc_surgery_pdf>-allergy.
    wa_xml-remarks = <fs_presc_surgery_pdf>-remarks.
    wa_xml-followdate = <fs_presc_surgery_pdf>-fdate.
    wa_xml-investigation = <fs_presc_surgery_pdf>-investigation.

*    SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_presc_surgery_pdf>-doctorid
*          INTO @DATA(doc_details).

    SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_surgery_pdf>-zcreatedby INTO @DATA(user_details).
    SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
    INTO @DATA(doc_details).


    wa_xml-degree  = doc_details-doctordegree.
    wa_xml-reg_no  = doc_details-doctorreg.
    wa_xml-docname_f = doc_details-doctorname.

*    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
*    ENTITY zhims_i_zopd_gs_med ALL FIELDS WITH
*    CORRESPONDING #( keys )
*    RESULT DATA(it_med).
*    IF it_med IS NOT INITIAL.
*      wa_xml-med_row = VALUE #( FOR lwa_med IN it_med
*                      ( medi_name  = lwa_med-Medcinname
*                        route = lwa_med-Route
*                        dosage   = lwa_med-Dosage
*                        value  = lwa_med-Value
*                        duration   = lwa_med-Duration
*                        when  = lwa_med-Zwhen ) ).
*    ENDIF.

    SORT : it_med BY slno ASCENDING.
    DATA(note_flag) = 1.
    LOOP AT it_med ASSIGNING FIELD-SYMBOL(<fs_presc_med>) .
      CONCATENATE <fs_presc_med>-medcinname '(' <fs_presc_med>-productstatus ')' INTO wa_med_row-medi_name  SEPARATED BY space.
*          wa_med_row-medi_name = <fs_presc_med>-medcinname.
      wa_med_row-route = <fs_presc_med>-route.
      wa_med_row-value = <fs_presc_med>-value.
      wa_med_row-dosage = <fs_presc_med>-dosage.
      wa_med_row-duration = <fs_presc_med>-duration.
      wa_med_row-when = <fs_presc_med>-zwhen.
      IF <fs_presc_med>-note IS NOT INITIAL.
        IF note_flag = 1.
          wa_note-notetxt = 'NOTE :'.
          note_flag += 1.
        ENDIF.
        CONCATENATE <fs_presc_med>-medcinname ':' <fs_presc_med>-note INTO wa_note-notevalue SEPARATED BY space.
        APPEND wa_note TO it_note.
        CLEAR:  wa_note.
      ENDIF.
      APPEND wa_med_row  TO  lt_med_row.
    ENDLOOP.
    MOVE-CORRESPONDING lt_med_row    TO wa_xml-med_row.
    MOVE-CORRESPONDING it_note TO wa_xml-note.

*    IF <fs_presc_surgery_pdf>- IS NOT INITIAL.
*      IF note_flag = 1.
*        wa_note-notetxt = 'NOTE :'.
*        note_flag += 1.
*      ENDIF.
*      CONCATENATE <fs_presc_surgery_pdf>- ':' <fs_presc_surgery_pdf>-note INTO wa_note-notevalue SEPARATED BY space.
*      APPEND wa_note TO it_note.
*      CLEAR:  wa_note.
*    ENDIF.

*** End of Change SAPEX


    DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
    CALL TRANSFORMATION zopd_doc_pres_gensurgery SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

    DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination_pres) =
          cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

        "adding headers
        DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
        lo_web_http_request_pres->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code_pres) = http_response_pres->get_status( ).
        DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


        DATA(cookies_pres) = http_response_pres->get_cookies(  ).
        DATA(http_response_body_pres) =  http_response_pres->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                              ).
        LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
          lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                         i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
        ENDLOOP.
        lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
        DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
        DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
        DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

    LOOP AT itab_pres INTO DATA(ls_tab_pres).

      IF sy-tabix EQ 1.
        SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len_pres) = strlen( ls_tab_pres ).
        w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

      ENDIF.

    ENDLOOP.

* Start Changes by Ishani Jana

        " Prepare form name based on location
        DATA(lv_form_name) = COND string( WHEN ls_patreg-zloc_detl = 'KOLKATA'
                                           THEN 'ZHIMS_DOC_GP_SURGERY'
                                          WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                           THEN 'ZSL_GENERAL_SURGERY' ).

        " Dynamically construct the endpoint string (Note the shorter URL path here)
        DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2_pres) =
        cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_GP_SURGERY' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

        "adding headers
        DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
        lo_web_http_request2_pres->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token_pres )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
        DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


        DATA lr_data_pres TYPE REF TO data.
        lr_data_pres = /ui2/cl_json=>generate(
          json        = lv_response2_pres
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data_pres IS BOUND.
          ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
          __json2abap(
            EXPORTING
              ir_input_data = <data3>
            CHANGING
              cr_abap_data  = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    TRY.

    DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3_pres) =
        cl_http_destination_provider=>create_by_url( lv_endpoint2 ).
*  cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_GP_SURGERY/templates/ZHIMS_DOC_GP_SURGERY' ).

        "create HTTP client by destination
        DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

        "adding headers
        DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
        lo_web_http_request3_pres->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token_pres )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

        ENDTRY.
        DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    DATA lr_data4 TYPE REF TO data.
    lr_data4 = /ui2/cl_json=>generate(
      json        = lv_response3_pres
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).
    IF lr_data4 IS BOUND.
      ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
      __json2abap(
        EXPORTING
          ir_input_data = <data4>
        CHANGING
          cr_abap_data  = rs_template
      ).
    ENDIF.
**********************************************************************
    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output_pres
            iv_xdp_layout   = rs_template-xdp_template
            is_options      = VALUE #(
              trace_level = 4 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
*             ev_pages        = DATA(lv_pages)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

    <fs_presc_surgery_pdf>-attachment = lv_pdf.
    <fs_presc_surgery_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE 'Prescription' <fs_presc_surgery_pdf>-opdbill  '.PDF' INTO <fs_presc_surgery_pdf>-filename.


*      MODIFY it_presc_nephro FROM <fs_presc_nephro_pdf> TRANSPORTING attachment mimetype filename WHERE zuid EQ <fs_presc_nephro_pdf>-zuid.
*      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*      ENTITY ZhimsIPrescNephro
*      UPDATE FIELDS ( attachment mimetype filename  )
*      WITH CORRESPONDING #( it_presc_nephro )
*      REPORTED DATA(report_pdf)
*      FAILED DATA(failed_pdf).

    MODIFY ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
    ENTITY zhims_i_zgensurgery_pres
    UPDATE FIELDS (  attachment mimetype filename )
    WITH CORRESPONDING #( it_presc_surgery )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

*    "Read changed data for action result
    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
    ENTITY zhims_i_zgensurgery_pres
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(dis).

    result = VALUE #( FOR diss IN dis
             ( %tky   = diss-%tky
               %param = diss ) ).



  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
       ENTITY zhims_i_zgensurgery_pres ALL FIELDS WITH
       CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
      ENTITY zhims_i_zgensurgery_pres
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phyresp phyheight phyweight phytemp phypulse phyrhythm
                      painscore painscreening phynote  )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname       = ls_pat_detl-patientname
                      gender            = ls_pat_detl-gender
                      patientid         = ls_pat_detl-patientid
                      opddate           = ls_pat_detl-opddate
                      doctorname        = ls_pat_detl-doctorname
                      doctorid          = ls_pat_detl-doctorid
                      age               = ls_pat_detl-age
                      ageunit           = ls_pat_detl-age_unit
                      payername         = ls_pat_detl-payername
                      phybp             =  ls_nur_detl-bodypres
                      phytemp           =  ls_nur_detl-bodytemp
                      phyresp           =  ls_nur_detl-resprate
                      phyheight         =  ls_nur_detl-height
                      phyweight         =  ls_nur_detl-weight
                      phynote           = ls_nur_detl-emrnote
                      phypulse          =  ls_nur_detl-pulse
                      phyrhythm         =  ls_nur_detl-resprate
                      painscore         = ls_nur_detl-painscore
                      painscreening     =   pain_screen
                  %control  = VALUE #(
                      patientname       = if_abap_behv=>mk-on
                      gender            = if_abap_behv=>mk-on
                      patientid         = if_abap_behv=>mk-on
                      opddate           = if_abap_behv=>mk-on
                      doctorname        = if_abap_behv=>mk-on
                      doctorid          = if_abap_behv=>mk-on
                      age               = if_abap_behv=>mk-on
                      ageunit           = if_abap_behv=>mk-on
                      payername         = if_abap_behv=>mk-on
                      phybp             = if_abap_behv=>mk-on
                      phytemp           = if_abap_behv=>mk-on
                      phyresp           = if_abap_behv=>mk-on
                      phyheight         = if_abap_behv=>mk-on
                      phyweight         = if_abap_behv=>mk-on
                      phyrhythm         = if_abap_behv=>mk-on
                      phypulse          = if_abap_behv=>mk-on
                      phynote           = if_abap_behv=>mk-on
                      painscore         = if_abap_behv=>mk-on
                      painscreening     = if_abap_behv=>mk-on

                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD system_datetime.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
      ENTITY zhims_i_zgensurgery_pres ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
      ENTITY zhims_i_zgensurgery_pres
      UPDATE FIELDS ( fdate  )
      WITH VALUE #( FOR ls_nurs IN it_nursing (
                                                %key = ls_nurs-%key
                                                %is_draft = ls_nurs-%is_draft
                                                fdate = sys_date
*                                                ztime =  systime_local
                                                %control = VALUE #(
                                                fdate = if_abap_behv=>mk-on
*                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zgs_pres_meddt
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_m TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zgs_pres_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        IF lt_tab IS NOT INITIAL. " Added
          ls_item-slno = lv_itemno.
        ELSE.
          lv_m = lv_m + 1.
          ls_item-slno = lv_m.
        ENDIF.


*        ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_gs_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  METHOD fetchprevious_data.
*-------------- Manjeet on Nov 2025-------------*

    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
        ENTITY zhims_i_zgensurgery_pres
        ALL FIELDS WITH
        CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).
      IF it_data[ 1 ]-fetchm = 'Yes'.

        SELECT patient_id FROM zopd_bill
           FOR ALL ENTRIES IN @keys
             WHERE opd_bill = @keys-opdbill
             INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zgensurgery_pres
          WHERE patientid  = @it_pat
          INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
        ENTITY zhims_i_zgensurgery_pres BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zgs_pres_med
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.


*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
           ENTITY zhims_i_zgensurgery_pres
           UPDATE FIELDS ( chiefcomp histprestillness allergy painscreening painscore painmanage medhist famhist sochist currmed
                           vitalsign genapp obesity emaciation conversant deformities abfconstitutional
                           pinkconjun ptosisabsent jaundice perrla otherseyes abfeyes
                           ltgn oralmucosa salglands pharyngealerythema bleeding swellingenmt othersenmt abfenmt
                           respiratoryeffort causcultation cpercussion palpationchest abfrespiratory
                           genitaliaabn prostrateenlarged abfgenitourinary
                           tender masses trachialshift thyroid nodules tendernessn deglutition bruits abfneck
                           abnormalgait digitalcyanosis wastingmuscle deformity limitmove abfmusculoskeletal
                           distension soft mass tendernessa1 bowelsounds organomegaly hernia prproctoscopy haemmorrhoids spasm fissure fistula growth tendernessa2 blood mucous otherabdomen abfabdomen
                           insskin ulcers swellings naildeformity varicoseveins wounds skinpalpation induration subcutaneousnodules abfskin
                           insbreast symmetry skinchanges nippledisc palpationbreast breastlump tendernessb abfbreast
                           neck axillae groin abflymphatic
                           diagnosis investigation medadvice hospitalization elos
                           remarks others fdate )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           chiefcomp         = ls_card-chief_comp
                           histprestillness  = ls_card-hist_prest_illness
                           allergy           = ls_card-allergy
                           painscreening     = ls_card-painscreening
                           painscore         = ls_card-painscore
                           painmanage        = ls_card-painmanage
                           medhist           = ls_card-med_hist
                           famhist           = ls_card-fam_hist
                           sochist           = ls_card-soc_hist
                           currmed           = ls_card-curr_med

                           vitalsign         = ls_card-vitalsign
                           genapp            = ls_card-genapp
                           obesity           = ls_card-obesity
                           emaciation        = ls_card-emaciation
                           conversant        = ls_card-conversant
                           deformities       = ls_card-deformities
                           abfconstitutional = ls_card-abfconstitutional
                           pinkconjun        = ls_card-pink_conjun
                           ptosisabsent      = ls_card-ptosis_absent
                           jaundice          = ls_card-jaundice
                           perrla            = ls_card-perrla
                           otherseyes        = ls_card-otherseyes
                           abfeyes           = ls_card-abfeyes

                           ltgn               = ls_card-ltgn
                           oralmucosa         = ls_card-oral_mucosa
                           salglands          = ls_card-sal_glands
                           pharyngealerythema = ls_card-pharyngeal_erythema
                           bleeding           = ls_card-bleeding
                           swellingenmt       = ls_card-swellingenmt
                           othersenmt         = ls_card-othersenmt
                           abfenmt            = ls_card-abfenmt

                           respiratoryeffort  = ls_card-respiratory_effort
                           causcultation      = ls_card-c_auscultation
                           cpercussion        = ls_card-c_percussion
                           palpationchest     = ls_card-palpation_chest
                           abfrespiratory     = ls_card-abfrespiratory

                           genitaliaabn       = ls_card-genitalia_abn
                           prostrateenlarged  = ls_card-prostrate_enlarged
                           abfgenitourinary   = ls_card-abfgenitourinary

                           tender             = ls_card-tender
                           masses             = ls_card-masses
                           trachialshift      = ls_card-trachial_shift
                           thyroid            = ls_card-thyroid
                           nodules            = ls_card-nodules
                           tendernessn        = ls_card-tendernessn
                           deglutition        = ls_card-deglutition
                           bruits             = ls_card-bruits
                           abfneck            = ls_card-abfneck

                           abnormalgait       = ls_card-abnormal_gait
                           digitalcyanosis    = ls_card-digital_cyanosis
                           wastingmuscle      = ls_card-wasting_muscle
                           deformity          = ls_card-deformity
                           limitmove          = ls_card-limit_move
                           abfmusculoskeletal = ls_card-abfmusculoskeletal

                           distension         = ls_card-distension
                           soft               = ls_card-soft
                           mass               = ls_card-mass
                           tendernessa1       = ls_card-tendernessa1
                           bowelsounds        = ls_card-bowel_sounds
                           organomegaly       = ls_card-organomegaly
                           hernia             = ls_card-hernia
                           prproctoscopy      = ls_card-prproctoscopy
                           haemmorrhoids      = ls_card-haemmorrhoids
                           spasm              = ls_card-spasm
                           fissure            = ls_card-fissure
                           fistula            = ls_card-fistula
                           growth             = ls_card-growth
                           tendernessa2       = ls_card-tendernessa2
                           blood              = ls_card-blood
                           mucous             = ls_card-mucous
                           otherabdomen       = ls_card-otherabdomen
                           abfabdomen         = ls_card-abfabdomen

                           insskin             = ls_card-ins_skin
                           ulcers              = ls_card-ulcers
                           swellings           = ls_card-swellings
                           naildeformity       = ls_card-nail_deformity
                           varicoseveins       = ls_card-varicose_veins
                           wounds              = ls_card-wounds
                           skinpalpation       = ls_card-skin_palpation
                           induration          = ls_card-induration
                           subcutaneousnodules = ls_card-subcutaneous_nodules
                           abfskin             = ls_card-abfskin

                           insbreast          = ls_card-ins_breast
                           symmetry           = ls_card-symmetry
                           skinchanges        = ls_card-skin_changes
                           nippledisc         = ls_card-nipple_disc
                           palpationbreast    = ls_card-palpation_breast
                           breastlump         = ls_card-breast_lump
                           tendernessb        = ls_card-tendernessb
                           abfbreast          = ls_card-abfbreast

                           neck               = ls_card-neck
                           axillae            = ls_card-axillae
                           groin              = ls_card-groin
                           abflymphatic       = ls_card-abflymphatic

                           diagnosis          = ls_card-diagnosis
                           investigation      = ls_card-investigation
                           medadvice          = ls_card-med_advice
                           hospitalization    = ls_card-hospitalization
                           elos               = ls_card-elos

                           remarks            = ls_card-remarks
                           others             = ls_card-others
                           fdate              = ls_card-fdate



                       %control  = VALUE #(

                           chiefcomp           = if_abap_behv=>mk-on
                           histprestillness    = if_abap_behv=>mk-on
                           allergy             = if_abap_behv=>mk-on
                           painscreening       = if_abap_behv=>mk-on
                           painscore           = if_abap_behv=>mk-on
                           painmanage          = if_abap_behv=>mk-on
                           medhist             = if_abap_behv=>mk-on
                           famhist             = if_abap_behv=>mk-on
                           sochist             = if_abap_behv=>mk-on
                           currmed             = if_abap_behv=>mk-on
                           vitalsign           = if_abap_behv=>mk-on
                           genapp              = if_abap_behv=>mk-on
                           obesity             = if_abap_behv=>mk-on
                           emaciation          = if_abap_behv=>mk-on
                           conversant          = if_abap_behv=>mk-on
                           deformities         = if_abap_behv=>mk-on
                           abfconstitutional   = if_abap_behv=>mk-on
                           pinkconjun          = if_abap_behv=>mk-on
                           ptosisabsent        = if_abap_behv=>mk-on
                           jaundice            = if_abap_behv=>mk-on
                           perrla              = if_abap_behv=>mk-on
                           otherseyes          = if_abap_behv=>mk-on
                           abfeyes             = if_abap_behv=>mk-on
                           ltgn                = if_abap_behv=>mk-on
                           oralmucosa          = if_abap_behv=>mk-on
                           salglands           = if_abap_behv=>mk-on
                           pharyngealerythema  = if_abap_behv=>mk-on
                           bleeding            = if_abap_behv=>mk-on
                           swellingenmt        = if_abap_behv=>mk-on
                           othersenmt          = if_abap_behv=>mk-on
                           abfenmt             = if_abap_behv=>mk-on
                           respiratoryeffort   = if_abap_behv=>mk-on
                           causcultation       = if_abap_behv=>mk-on
                           cpercussion         = if_abap_behv=>mk-on
                           palpationchest      = if_abap_behv=>mk-on
                           abfrespiratory      = if_abap_behv=>mk-on
                           genitaliaabn        = if_abap_behv=>mk-on
                           prostrateenlarged   = if_abap_behv=>mk-on
                           abfgenitourinary    = if_abap_behv=>mk-on
                           tender              = if_abap_behv=>mk-on
                           masses              = if_abap_behv=>mk-on
                           trachialshift       = if_abap_behv=>mk-on
                           thyroid             = if_abap_behv=>mk-on
                           nodules             = if_abap_behv=>mk-on
                           tendernessn         = if_abap_behv=>mk-on
                           deglutition         = if_abap_behv=>mk-on
                           bruits              = if_abap_behv=>mk-on
                           abfneck             = if_abap_behv=>mk-on
                           abnormalgait        = if_abap_behv=>mk-on
                           digitalcyanosis     = if_abap_behv=>mk-on
                           wastingmuscle       = if_abap_behv=>mk-on
                           deformity           = if_abap_behv=>mk-on
                           limitmove           = if_abap_behv=>mk-on
                           abfmusculoskeletal  = if_abap_behv=>mk-on
                           distension          = if_abap_behv=>mk-on
                           soft                = if_abap_behv=>mk-on
                           mass                = if_abap_behv=>mk-on
                           tendernessa1        = if_abap_behv=>mk-on
                           bowelsounds         = if_abap_behv=>mk-on
                           organomegaly        = if_abap_behv=>mk-on
                           hernia              = if_abap_behv=>mk-on
                           prproctoscopy       = if_abap_behv=>mk-on
                           haemmorrhoids       = if_abap_behv=>mk-on
                           spasm               = if_abap_behv=>mk-on
                           fissure             = if_abap_behv=>mk-on
                           fistula             = if_abap_behv=>mk-on
                           growth              = if_abap_behv=>mk-on
                           tendernessa2        = if_abap_behv=>mk-on
                           blood               = if_abap_behv=>mk-on
                           mucous              = if_abap_behv=>mk-on
                           otherabdomen        = if_abap_behv=>mk-on
                           abfabdomen          = if_abap_behv=>mk-on
                           insskin             = if_abap_behv=>mk-on
                           ulcers              = if_abap_behv=>mk-on
                           swellings           = if_abap_behv=>mk-on
                           naildeformity       = if_abap_behv=>mk-on
                           varicoseveins       = if_abap_behv=>mk-on
                           wounds              = if_abap_behv=>mk-on
                           skinpalpation       = if_abap_behv=>mk-on
                           induration          = if_abap_behv=>mk-on
                           subcutaneousnodules = if_abap_behv=>mk-on
                           abfskin             = if_abap_behv=>mk-on
                           insbreast           = if_abap_behv=>mk-on
                           symmetry            = if_abap_behv=>mk-on
                           skinchanges         = if_abap_behv=>mk-on
                           nippledisc          = if_abap_behv=>mk-on
                           palpationbreast     = if_abap_behv=>mk-on
                           breastlump          = if_abap_behv=>mk-on
                           tendernessb         = if_abap_behv=>mk-on
                           abfbreast           = if_abap_behv=>mk-on
                           neck                = if_abap_behv=>mk-on
                           axillae             = if_abap_behv=>mk-on
                           groin               = if_abap_behv=>mk-on
                           abflymphatic        = if_abap_behv=>mk-on
                           diagnosis           = if_abap_behv=>mk-on
                           investigation       = if_abap_behv=>mk-on
                           medadvice           = if_abap_behv=>mk-on
                           hospitalization     = if_abap_behv=>mk-on
                           elos                = if_abap_behv=>mk-on
                           remarks             = if_abap_behv=>mk-on
                           others              = if_abap_behv=>mk-on
                           fdate               = if_abap_behv=>mk-on


                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*


        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid      = wa_data-zuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          ls_child-medcinname = ls_item-medcinname.
          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.
        ENDLOOP.


        MODIFY ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
        ENTITY zhims_i_zgensurgery_pres
        CREATE BY \_med
        AUTO FILL CID
        FIELDS ( medcinname route dosage value duration zwhen note )
        WITH VALUE #(
        FOR ls_c IN lt_child
          ( %is_draft = if_abap_behv=>mk-on
            %key      = wa_data-%key          " parent key
            %target   = VALUE #(
              ( %is_draft = if_abap_behv=>mk-on
                medcinname = ls_c-medcinname
                route      = ls_c-route
                dosage     = ls_c-dosage
                value      = ls_c-value
                duration   = ls_c-duration
                zwhen      = ls_c-zwhen
                note       = ls_c-note
                %control = VALUE #(
                  medcinname = if_abap_behv=>mk-on
                  route      = if_abap_behv=>mk-on
                  dosage     = if_abap_behv=>mk-on
                  value      = if_abap_behv=>mk-on
                  duration   = if_abap_behv=>mk-on
                  zwhen      = if_abap_behv=>mk-on
                  note       = if_abap_behv=>mk-on
                )
              )
            )
          )
      )
  REPORTED DATA(it_reported)
  FAILED DATA(it_failed)
  MAPPED DATA(it_mapped).




      ENDIF.
    ENDLOOP.




  ENDMETHOD.

*  METHOD mandatory_field_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zgensurgery_pres.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_zgensurgery_pres.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_zgensurgery_pres IN LOCAL MODE
*    ENTITY zhims_i_zgensurgery_pres
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zgensurgery_pres
*                FROM VALUE #( ( %key = entity-%key  ) )
*                REQUEST permission_request
*                RESULT DATA(permission_result)
*                FAILED DATA(failed_permission_result)
*                REPORTED DATA(reported_permission_result).
*
*      LOOP AT components_permission_request INTO component_permission_request.
*
*        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
*        "So we have to retrieve the information for the current entity
*        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure
*
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zgensurgery_pres.
*
*          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
*          "add the value via assigning value to the field of a structure
*
*          CLEAR reported_patient.
*          reported_patient-%tky = entity-%tky.
*          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
*          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
*          DATA(error_lable) = CONV string( '' ).
*          TRY.
*              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_lable = error_name.
*          ENDTRY.
*          reported_patient-%msg = new_message_with_text(
*                                                           severity = if_abap_behv_message=>severity-error
*                                                           text       = |Mandatory field { error_lable } is Empty| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient  TO reported-zhims_i_zgensurgery_pres.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.

ENDCLASS.
