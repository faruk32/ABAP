CLASS lhc_zhimsiprescmedicine DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhimsiprescmedicine RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhimsiprescmedicine RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhimsiprescmedicine RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescmedicine~print RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescmedicine~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescmedicine~system_datetime.
    METHODS set_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescmedicine~set_data.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhimsiprescmedicine~mandatory_field_check.
    METHODS mandatory_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhimsiprescmedicine~mandatory_check.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescmedicine\_med.

ENDCLASS.

CLASS lhc_zhimsiprescmedicine IMPLEMENTATION.

  METHOD get_instance_features.
*    DATA reported_patient LIKE LINE OF reported-zhimsiprescmedicine.
*    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
*    ENTITY  zhimsiprescmedicine ALL FIELDS WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_med).


*    LOOP AT lt_med ASSIGNING FIELD-SYMBOL(<fs_med>).
*      APPEND VALUE #( %tky = <fs_med>-%tky
*         %field-followdate = COND #( WHEN <fs_med>-hospitalization = 'NO'
*                        THEN if_abap_behv=>fc-f-mandatory
*                        ELSE if_abap_behv=>fc-f-unrestricted )
*        ) TO result.
*
*    ENDLOOP.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'GEN_MED'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
    ENTITY zhimsiprescmedicine ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_medi).
    LOOP AT  lt_medi INTO DATA(ls_medi).

      APPEND VALUE #(
    %tky = ls_medi-%tky

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print  = COND #( WHEN ls_medi-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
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
    WHERE appname = 'GEN_MED'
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
*------------------------ Table1
    TYPES : BEGIN OF st_trow1,
              hr     TYPE  string,
              weight TYPE string,
            END OF st_trow1,
            BEGIN OF st_trow2,
              bp     TYPE  string,
              height TYPE string,
            END OF st_trow2,
            BEGIN OF st_trow3,
              rr   TYPE  string,
              spo2 TYPE string,
            END OF st_trow3,
            BEGIN OF st_trow4,
              nutrition_y TYPE  string,
              nutrition_n TYPE string,
            END OF st_trow4.
*------------------------Left Table
    TYPES : BEGIN OF st_row2,
              ear_y TYPE  string,
              ear_n TYPE string,
            END OF st_row2,
            BEGIN OF st_row3,
              dent_y TYPE string,
              dent_n TYPE string,
            END OF st_row3,
            BEGIN OF st_row4,
              phar_y TYPE string,
              phar_n TYPE string,
            END OF st_row4,
            BEGIN OF st_row5,
              hear_y TYPE string,
              hear_n TYPE string,
            END OF st_row5,
            BEGIN OF st_row6,
              otos_y TYPE string,
              otos_n TYPE string,
            END OF st_row6,
            BEGIN OF st_row7,
              sinus_y TYPE string,
              sinus_n TYPE string,
            END OF st_row7,
            BEGIN OF st_row8,
              earsabn TYPE string,
            END OF st_row8,
            BEGIN OF st_row9,
              neckten_y TYPE string,
              neckten_n TYPE string,
            END OF st_row9,
            BEGIN OF st_row10,
              trach_y TYPE string,
              trach_n TYPE string,
            END OF st_row10,
            BEGIN OF st_row11,
              jvp_y TYPE string,
              jvp_n TYPE string,
            END OF st_row11,
            BEGIN OF st_row12,
              goit_y TYPE string,
              goit_n TYPE string,
            END OF st_row12,
            BEGIN OF st_row13,
              neckabn TYPE string,
            END OF st_row13,
            BEGIN OF st_row14,
              gasten_y TYPE string,
              gasten_n TYPE string,
            END OF st_row14,
            BEGIN OF st_row15,
              bow_y TYPE string,
              bow_n TYPE string,
            END OF st_row15,
            BEGIN OF st_row16,
              ascit_y TYPE string,
              ascit_n TYPE string,
            END OF st_row16,
            BEGIN OF st_row17,
              orgn_y TYPE string,
              orgn_n TYPE string,
            END OF st_row17,
            BEGIN OF st_row18,
              pr_y TYPE string,
              pr_n TYPE string,
            END OF st_row18,
            BEGIN OF st_row19,
              hern_y TYPE string,
              hern_n TYPE string,
            END OF st_row19,
            BEGIN OF st_row20,
              anys_y TYPE string,
              anys_n TYPE string,
            END OF st_row20,
            BEGIN OF st_row21,
              gastroabn TYPE string,
            END OF st_row21,
            BEGIN OF st_row22,
              cran_y TYPE string,
              cran_n TYPE string,
            END OF st_row22,
            BEGIN OF st_row23,
              atax_y TYPE string,
              atax_n TYPE string,
            END OF st_row23,
            BEGIN OF st_row24,
              dtrs_y TYPE string,
              dtrs_n TYPE string,
            END OF st_row24,
            BEGIN OF st_row25,
              supe_y TYPE string,
              supe_n TYPE string,
            END OF st_row25,
            BEGIN OF st_row26,
              sens_y TYPE string,
              sens_n TYPE string,
            END OF st_row26,
            BEGIN OF st_row27,
              tone_y TYPE string,
              tone_n TYPE string,
            END OF st_row27,
            BEGIN OF st_row28,
              neuroabn TYPE string,
            END OF st_row28.

    TYPES: BEGIN OF st_rrow2,
             conj_y TYPE string,
             conj_n TYPE string,
           END OF st_rrow2,
           BEGIN OF st_rrow3,
             ptos_y TYPE string,
             ptos_n TYPE string,
           END OF st_rrow3,
           BEGIN OF st_rrow4,
             perr_y TYPE string,
             perr_n TYPE string,
           END OF st_rrow4,
           BEGIN OF st_rrow5,
             jaun_y TYPE string,
             jaun_n TYPE string,
           END OF st_rrow5,
           BEGIN OF st_rrow6,
             fund_y TYPE string,
             fund_n TYPE string,
           END OF st_rrow6,
           BEGIN OF st_rrow7,
             eyeabn TYPE string,
           END OF st_rrow7,
           BEGIN OF st_rrow8,
             resp_y TYPE string,
             resp_n TYPE string,
           END OF st_rrow8,
           BEGIN OF st_rrow9,
             palp_y TYPE string,
             palp_n TYPE string,
           END OF st_rrow9,
           BEGIN OF st_rrow10,
             prec_y TYPE string,
             prec_n TYPE string,
           END OF st_rrow10,
           BEGIN OF st_rrow11,
             brth_y TYPE string,
             brth_n TYPE string,
           END OF st_rrow11,
           BEGIN OF st_rrow12,
             advn_y TYPE string,
             advn_n TYPE string,
           END OF st_rrow12,
           BEGIN OF st_rrow13,
             respabn TYPE string,
           END OF st_rrow13,
           BEGIN OF st_rrow14,
             gait_y TYPE string,
             gait_n TYPE string,
           END OF st_rrow14,
           BEGIN OF st_rrow15,
             club_y TYPE string,
             club_n TYPE string,
           END OF st_rrow15,
           BEGIN OF st_rrow16,
             swel_y TYPE string,
             swel_n TYPE string,
           END OF st_rrow16,
           BEGIN OF st_rrow17,
             rom_y TYPE string,
             rom_n TYPE string,
           END OF st_rrow17,
           BEGIN OF st_rrow18,
             musabn TYPE string,
           END OF st_rrow18,
           BEGIN OF st_rrow19,
             peri_y TYPE string,
             peri_n TYPE string,
           END OF st_rrow19,
           BEGIN OF st_rrow20,
             arte_y TYPE string,
             arte_n TYPE string,
           END OF st_rrow20,
           BEGIN OF st_rrow21,
             cord_y TYPE string,
             cord_n TYPE string,
           END OF st_rrow21,
           BEGIN OF st_rrow22,
             heart_y TYPE string,
             heart_n TYPE string,
           END OF st_rrow22,
           BEGIN OF st_rrow23,
             murm_y TYPE string,
             murm_n TYPE string,
           END OF st_rrow23,
           BEGIN OF st_rrow24,
             ext_y TYPE string,
             ext_n TYPE string,
           END OF st_rrow24,
           BEGIN OF st_rrow25,
             vein_y TYPE string,
             vein_n TYPE string,
           END OF st_rrow25,
           BEGIN OF st_rrow26,
             cardioabn TYPE string,
           END OF st_rrow26,
           BEGIN OF st_rrow27,
             cons_y TYPE string,
             cons_n TYPE string,
           END OF st_rrow27,
           BEGIN OF st_rrow28,
             orie_y TYPE string,
             orie_n TYPE string,
           END OF st_rrow28,
           BEGIN OF st_rrow29,
             memo_y TYPE string,
             memo_n TYPE string,
           END OF st_rrow29,
           BEGIN OF st_rrow30,
             afct_y TYPE string,
             afct_n TYPE string,
           END OF st_rrow30,
           BEGIN OF st_rrow31,
             mood_y TYPE string,
             mood_n TYPE string,
           END OF st_rrow31,
           BEGIN OF st_rrow32,
             judg_y TYPE string,
             judg_n TYPE string,
           END OF st_rrow32,
           BEGIN OF st_rrow33,
             psychiabn TYPE string,
           END OF st_rrow33.
*------------------------ Table4
    TYPES: BEGIN OF st_lrow2,
             rash_y TYPE string,
             rash_n TYPE string,
           END OF st_lrow2,
           BEGIN OF st_lrow3,
             skpal_y TYPE string,
             skpal_n TYPE string,
           END OF st_lrow3,
           BEGIN OF st_lrow4,
             turg_y TYPE string,
             turg_n TYPE string,
           END OF st_lrow4,
           BEGIN OF st_lrow5,
             warm_y TYPE string,
             warm_n TYPE string,
           END OF st_lrow5,
           BEGIN OF st_lrow6,
             edem_y TYPE string,
             edem_n TYPE string,
           END OF st_lrow6,
           BEGIN OF st_lrow7,
             skinabn TYPE string,
           END OF st_lrow7,
           BEGIN OF st_lrow8,
             brst_y TYPE string,
             brst_n TYPE string,
           END OF st_lrow8,
           BEGIN OF st_lrow9,
             shpe_y TYPE string,
             shpe_n TYPE string,
           END OF st_lrow9,
           BEGIN OF st_lrow10,
             chestabn TYPE string,
           END OF st_lrow10.

    TYPES: BEGIN OF st_srow2,
             cerv_y TYPE string,
             cerv_n TYPE string,
           END OF st_srow2,
           BEGIN OF st_srow3,
             axil_y TYPE string,
             axil_n TYPE string,
           END OF st_srow3,
           BEGIN OF st_srow4,
             ingu_y TYPE string,
             ingu_n TYPE string,
           END OF st_srow4,
           BEGIN OF st_srow5,
             epit_y TYPE string,
             epit_n TYPE string,
           END OF st_srow5,
           BEGIN OF st_srow6,
             ring_y TYPE string,
             ring_n TYPE string,
           END OF st_srow6,
           BEGIN OF st_srow7,
             lymphabn TYPE string,
           END OF st_srow7.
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
             opdbill       TYPE zpresc_nephro-opd_bill,
             uhid          TYPE zpresc_nephro-patientid,
             patname       TYPE string,
             docname       TYPE zpresc_nephro-doctorname,
             billdate      TYPE zpresc_nephro-opddate,
             patage        TYPE string,
             gender        TYPE zpresc_nephro-gender,
             vistdate      TYPE zpresc_nephro-zdate,
             payername     TYPE zpresc_nephro-payername,
             chiefvalue    TYPE string,
             present_his   TYPE string,
             allergy       TYPE string,
             nopain        TYPE string,
             pain          TYPE string,
             pain_m_n      TYPE string,
             pain_m_y      TYPE string,
             pain_scoretxt TYPE string,
             pain_score    TYPE string,
             past_medi     TYPE string,
             family_hist   TYPE string,
             social_hist   TYPE string,
             current_medi  TYPE string,
             ztemp         TYPE string,
             nutri_y       TYPE string,
*             nutri_n       TYPE string,
*------------------------Table1
             trow1         TYPE STANDARD TABLE OF st_trow1 WITH EMPTY KEY,
             trow2         TYPE STANDARD TABLE OF st_trow2 WITH EMPTY KEY,
             trow3         TYPE STANDARD TABLE OF st_trow3 WITH EMPTY KEY,
*             TRow4         TYPE STANDARD TABLE OF st_trow4 WITH EMPTY KEY,
             appearance    TYPE string,
*------------------------Left Table
             row2          TYPE STANDARD TABLE OF st_row2 WITH EMPTY KEY,
             row3          TYPE STANDARD TABLE OF st_row3 WITH EMPTY KEY,
             row4          TYPE STANDARD TABLE OF st_row4 WITH EMPTY KEY,
             row5          TYPE STANDARD TABLE OF st_row5 WITH EMPTY KEY,
             row6          TYPE STANDARD TABLE OF st_row6 WITH EMPTY KEY,
             row7          TYPE STANDARD TABLE OF st_row7 WITH EMPTY KEY,
             row8          TYPE STANDARD TABLE OF st_row8 WITH EMPTY KEY,
             row9          TYPE STANDARD TABLE OF st_row9 WITH EMPTY KEY,
             row10         TYPE STANDARD TABLE OF st_row10 WITH EMPTY KEY,
             row11         TYPE STANDARD TABLE OF st_row11 WITH EMPTY KEY,
             row12         TYPE STANDARD TABLE OF st_row12 WITH EMPTY KEY,
             row14         TYPE STANDARD TABLE OF st_row14 WITH EMPTY KEY,
             row13         TYPE STANDARD TABLE OF st_row13 WITH EMPTY KEY,
             row15         TYPE STANDARD TABLE OF st_row15 WITH EMPTY KEY,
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
*------------------------Right Table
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
             rrow32        TYPE STANDARD TABLE OF st_rrow32 WITH EMPTY KEY,
             rrow33        TYPE STANDARD TABLE OF st_rrow33 WITH EMPTY KEY,

*             earsabn       TYPE string,
*             neckabn       TYPE string,
*             gastroabn     TYPE string,
*             neuroabn      TYPE string,
*             eyeabn        TYPE string,
*             respabn       TYPE string,
*             musabn        TYPE string,
*             cardioabn     TYPE string,
*             psychiabn     TYPE string,
*------------------------ Table4
             lrow2         TYPE STANDARD TABLE OF st_lrow2 WITH EMPTY KEY,
             lrow3         TYPE STANDARD TABLE OF st_lrow3 WITH EMPTY KEY,
             lrow4         TYPE STANDARD TABLE OF st_lrow4 WITH EMPTY KEY,
             lrow5         TYPE STANDARD TABLE OF st_lrow5 WITH EMPTY KEY,
             lrow6         TYPE STANDARD TABLE OF st_lrow6 WITH EMPTY KEY,
             lrow7         TYPE STANDARD TABLE OF st_lrow7 WITH EMPTY KEY,
             lrow8         TYPE STANDARD TABLE OF st_lrow8 WITH EMPTY KEY,
             lrow9         TYPE STANDARD TABLE OF st_lrow9 WITH EMPTY KEY,
             lrow10        TYPE STANDARD TABLE OF st_lrow10 WITH EMPTY KEY,
*             skinabn       TYPE string,
*             chestabn      TYPE string,
*------------------------ Table4
             srow2         TYPE STANDARD TABLE OF st_srow2 WITH EMPTY KEY,
             srow3         TYPE STANDARD TABLE OF st_srow3 WITH EMPTY KEY,
             srow4         TYPE STANDARD TABLE OF st_srow4 WITH EMPTY KEY,
             srow5         TYPE STANDARD TABLE OF st_srow5 WITH EMPTY KEY,
             srow6         TYPE STANDARD TABLE OF st_srow6 WITH EMPTY KEY,
             srow7         TYPE STANDARD TABLE OF st_srow7 WITH EMPTY KEY,

*             lymphabn      TYPE string,
             prodiago      TYPE string,
             inv_plan      TYPE string,
             med_row       TYPE STANDARD TABLE OF st_med_row WITH EMPTY KEY,
             note          TYPE TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             main_treat    TYPE string,
*             remarks       TYPE string,
             ifoth         TYPE string,
             followdate    TYPE string,
             docname_f     TYPE string,
             degree        TYPE string,
             reg_no        TYPE string,
             hr_yes        TYPE string,
             hr_no         TYPE string,
*             elos          TYPE string,
             curr_date     TYPE string,
             curr_time     TYPE string,
             signature     TYPE xstring,
           END OF st_xml.
    DATA : lt_xml TYPE STANDARD TABLE OF st_xml,
           wa_xml TYPE st_xml.
    DATA: lt_trow1 TYPE STANDARD TABLE OF st_trow1,
          wa_trow1 TYPE st_trow1,
          lt_trow2 TYPE STANDARD TABLE OF st_trow2,
          wa_trow2 TYPE st_trow2,
          lt_trow3 TYPE STANDARD TABLE OF st_trow3,
          wa_trow3 TYPE st_trow3,
          lt_trow4 TYPE STANDARD TABLE OF st_trow4,
          wa_trow4 TYPE st_trow4.

    DATA: lt_row2  TYPE STANDARD TABLE OF st_row2,
          wa_row2  TYPE st_row2,
          lt_row3  TYPE STANDARD TABLE OF st_row3,
          wa_row3  TYPE st_row3,
          lt_row4  TYPE STANDARD TABLE OF st_row4,
          wa_row4  TYPE st_row4,
          lt_row5  TYPE STANDARD TABLE OF st_row5,
          wa_row5  TYPE st_row5,
          lt_row6  TYPE STANDARD TABLE OF st_row6,
          wa_row6  TYPE st_row6,
          lt_row7  TYPE STANDARD TABLE OF st_row7,
          wa_row7  TYPE st_row7,
          lt_row8  TYPE STANDARD TABLE OF st_row8,
          wa_row8  TYPE st_row8,
          lt_row9  TYPE STANDARD TABLE OF st_row9,
          wa_row9  TYPE st_row9,
          lt_row10 TYPE STANDARD TABLE OF st_row10,
          wa_row10 TYPE st_row10,
          lt_row11 TYPE STANDARD TABLE OF st_row11,
          wa_row11 TYPE st_row11,
          lt_row12 TYPE STANDARD TABLE OF st_row12,
          wa_row12 TYPE st_row12,
          lt_row13 TYPE STANDARD TABLE OF st_row13,
          wa_row13 TYPE st_row13,

          lt_row14 TYPE STANDARD TABLE OF st_row14,
          wa_row14 TYPE st_row14,
          lt_row15 TYPE STANDARD TABLE OF st_row15,
          wa_row15 TYPE st_row15,
          lt_row16 TYPE STANDARD TABLE OF st_row16,
          wa_row16 TYPE st_row16,
          lt_row17 TYPE STANDARD TABLE OF st_row17,
          wa_row17 TYPE st_row17,
          lt_row18 TYPE STANDARD TABLE OF st_row18,
          wa_row18 TYPE st_row18,
          lt_row19 TYPE STANDARD TABLE OF st_row19,
          wa_row19 TYPE st_row19,
          lt_row20 TYPE STANDARD TABLE OF st_row20,
          wa_row20 TYPE st_row20,
          lt_row21 TYPE STANDARD TABLE OF st_row21,
          wa_row21 TYPE st_row21,
          lt_row22 TYPE STANDARD TABLE OF st_row22,
          wa_row22 TYPE st_row22,
          lt_row23 TYPE STANDARD TABLE OF st_row23,
          wa_row23 TYPE st_row23,
          lt_row24 TYPE STANDARD TABLE OF st_row24,
          wa_row24 TYPE st_row24,
          lt_row25 TYPE STANDARD TABLE OF st_row25,
          wa_row25 TYPE st_row25,
          lt_row26 TYPE STANDARD TABLE OF st_row26,
          wa_row26 TYPE st_row26,
          lt_row27 TYPE STANDARD TABLE OF st_row27,
          wa_row27 TYPE st_row27,
          lt_row28 TYPE STANDARD TABLE OF st_row28,
          wa_row28 TYPE st_row28.

    DATA:lt_rrow2  TYPE STANDARD TABLE OF st_rrow2,
         wa_rrow2  TYPE st_rrow2,
         lt_rrow3  TYPE STANDARD TABLE OF st_rrow3,
         wa_rrow3  TYPE st_rrow3,
         lt_rrow4  TYPE STANDARD TABLE OF  st_rrow4,
         wa_rrow4  TYPE st_rrow4,
         lt_rrow5  TYPE STANDARD TABLE OF  st_rrow5,
         wa_rrow5  TYPE st_rrow5,
         lt_rrow6  TYPE STANDARD TABLE OF  st_rrow6,
         wa_rrow6  TYPE st_rrow6,
         lt_rrow7  TYPE STANDARD TABLE OF  st_rrow7,
         wa_rrow7  TYPE st_rrow7,
         lt_rrow8  TYPE STANDARD TABLE OF  st_rrow8,
         wa_rrow8  TYPE st_rrow8,
         lt_rrow9  TYPE STANDARD TABLE OF  st_rrow9,
         wa_rrow9  TYPE st_rrow9,
         lt_rrow10 TYPE STANDARD TABLE OF  st_rrow10,
         wa_rrow10 TYPE st_rrow10,
         lt_rrow11 TYPE STANDARD TABLE OF  st_rrow11,
         wa_rrow11 TYPE st_rrow11,
         lt_rrow12 TYPE STANDARD TABLE OF  st_rrow12,
         wa_rrow12 TYPE st_rrow12,
         lt_rrow13 TYPE STANDARD TABLE OF  st_rrow13,
         wa_rrow13 TYPE st_rrow13,
         lt_rrow14 TYPE STANDARD TABLE OF  st_rrow14,
         wa_rrow14 TYPE st_rrow14,
         lt_rrow15 TYPE STANDARD TABLE OF  st_rrow15,
         wa_rrow15 TYPE st_rrow15,
         lt_rrow16 TYPE STANDARD TABLE OF  st_rrow16,
         wa_rrow16 TYPE st_rrow16,
         lt_rrow17 TYPE STANDARD TABLE OF  st_rrow17,
         wa_rrow17 TYPE st_rrow17,
         lt_rrow18 TYPE STANDARD TABLE OF  st_rrow18,
         wa_rrow18 TYPE st_rrow18,
         lt_rrow19 TYPE STANDARD TABLE OF  st_rrow19,
         wa_rrow19 TYPE st_rrow19,
         lt_rrow20 TYPE STANDARD TABLE OF  st_rrow20,
         wa_rrow20 TYPE st_rrow20,
         lt_rrow21 TYPE STANDARD TABLE OF  st_rrow21,
         wa_rrow21 TYPE st_rrow21,
         lt_rrow22 TYPE STANDARD TABLE OF  st_rrow22,
         wa_rrow22 TYPE st_rrow22,
         lt_rrow23 TYPE STANDARD TABLE OF  st_rrow23,
         wa_rrow23 TYPE st_rrow23,
         lt_rrow24 TYPE STANDARD TABLE OF  st_rrow24,
         wa_rrow24 TYPE st_rrow24,
         lt_rrow25 TYPE STANDARD TABLE OF  st_rrow25,
         wa_rrow25 TYPE st_rrow25,
         lt_rrow26 TYPE STANDARD TABLE OF  st_rrow26,
         wa_rrow26 TYPE st_rrow26,
         lt_rrow27 TYPE STANDARD TABLE OF  st_rrow27,
         wa_rrow27 TYPE st_rrow27,
         lt_rrow28 TYPE STANDARD TABLE OF  st_rrow28,
         wa_rrow28 TYPE st_rrow28,
         lt_rrow29 TYPE STANDARD TABLE OF  st_rrow29,
         wa_rrow29 TYPE st_rrow29,
         lt_rrow30 TYPE STANDARD TABLE OF  st_rrow30,
         wa_rrow30 TYPE st_rrow30,
         lt_rrow31 TYPE STANDARD TABLE OF  st_rrow31,
         wa_rrow31 TYPE st_rrow31,
         lt_rrow32 TYPE STANDARD TABLE OF  st_rrow32,
         wa_rrow32 TYPE st_rrow32,
         lt_rrow33 TYPE STANDARD TABLE OF  st_rrow33,
         wa_rrow33 TYPE st_rrow33.

    DATA: lt_lrow2  TYPE STANDARD TABLE OF st_lrow2,
          wa_lrow2  TYPE st_lrow2,
          lt_lrow3  TYPE STANDARD TABLE OF st_lrow3,
          wa_lrow3  TYPE st_lrow3,
          lt_lrow4  TYPE STANDARD TABLE OF st_lrow4,
          wa_lrow4  TYPE st_lrow4,
          lt_lrow5  TYPE STANDARD TABLE OF st_lrow5,
          wa_lrow5  TYPE st_lrow5,
          lt_lrow6  TYPE STANDARD TABLE OF st_lrow6,
          wa_lrow6  TYPE st_lrow6,
          lt_lrow7  TYPE STANDARD TABLE OF st_lrow7,
          wa_lrow7  TYPE st_lrow7,
          lt_lrow8  TYPE STANDARD TABLE OF st_lrow8,
          wa_lrow8  TYPE st_lrow8,
          lt_lrow9  TYPE STANDARD TABLE OF st_lrow9,
          wa_lrow9  TYPE st_lrow9,
          lt_lrow10 TYPE STANDARD TABLE OF st_lrow10,
          wa_lrow10 TYPE st_lrow10.

    DATA: lt_srow2 TYPE STANDARD TABLE OF st_srow2,
          wa_srow2 TYPE st_srow2,
          lt_srow3 TYPE STANDARD TABLE OF st_srow3,
          wa_srow3 TYPE st_srow3,
          lt_srow4 TYPE STANDARD TABLE OF st_srow4,
          wa_srow4 TYPE st_srow4,
          lt_srow5 TYPE STANDARD TABLE OF st_srow5,
          wa_srow5 TYPE st_srow5,
          lt_srow6 TYPE STANDARD TABLE OF st_srow6,
          wa_srow6 TYPE st_srow6,
          lt_srow7 TYPE STANDARD TABLE OF st_srow7,
          wa_srow7 TYPE st_srow7.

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

    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
        ENTITY zhimsiprescmedicine
        ALL FIELDS
        WITH CORRESPONDING #(  keys )
        RESULT DATA(it_presc_medicine).

    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
ENTITY zhimsiprescmedicine BY \_med
ALL FIELDS
WITH CORRESPONDING #( it_presc_medicine )
RESULT DATA(it_med).

    LOOP AT it_presc_medicine ASSIGNING FIELD-SYMBOL(<fs_presc_medicine_pdf>).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @<fs_presc_medicine_pdf>-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_presc_medicine_pdf>-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @<fs_presc_medicine_pdf>-opdbill AND doctorid = @<fs_presc_medicine_pdf>-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_presc_medicine_pdf>-patientid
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

      wa_xml-opdbill        = <fs_presc_medicine_pdf>-opdbill.
*      wa_xml-patname        = ls_payer-pat_name.
      wa_xml-docname        = ls_clinic-docname.
      wa_xml-billdate       = ls_payer-zdate.
      wa_xml-uhid           = <fs_presc_medicine_pdf>-patientid.
      wa_xml-gender         = ls_patreg-zgender.
      wa_xml-vistdate       = ls_clinic-book_date.
      wa_xml-payername      = ls_payer-payername.
      wa_xml-chiefvalue     =  <fs_presc_medicine_pdf>-chiefcomp.
      wa_xml-present_his    = <fs_presc_medicine_pdf>-histprestillness.
      wa_xml-allergy    = <fs_presc_medicine_pdf>-allergy.

      IF <fs_presc_medicine_pdf>-painscreening = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_medicine_pdf>-painscore.
      ENDIF.
      IF <fs_presc_medicine_pdf>-painmanage = 'YES'.
        wa_xml-pain_m_n      = '0'.
        wa_xml-pain_m_y      = '1'.
      ELSEIF <fs_presc_medicine_pdf>-painmanage = 'NO'.
        wa_xml-pain_m_n      = '1'.
        wa_xml-pain_m_y      = '0'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-medhist IS NOT INITIAL .
        wa_xml-past_medi = <fs_presc_medicine_pdf>-medhist.
      ELSE.
        wa_xml-past_medi = ''.
      ENDIF.
      IF  <fs_presc_medicine_pdf>-famhist IS NOT INITIAL .
        wa_xml-family_hist = <fs_presc_medicine_pdf>-famhist.
      ELSE.
        wa_xml-family_hist = ''.
      ENDIF.
      IF  <fs_presc_medicine_pdf>-sochist IS NOT INITIAL.
        wa_xml-social_hist = <fs_presc_medicine_pdf>-sochist.
      ELSE.
        wa_xml-social_hist = ''.
      ENDIF.

      wa_xml-current_medi = <fs_presc_medicine_pdf>-currmed.

      wa_trow1-hr = <fs_presc_medicine_pdf>-phyhr.
      wa_trow1-weight = <fs_presc_medicine_pdf>-phyweight.

      wa_trow2-bp = <fs_presc_medicine_pdf>-phybp.
      wa_trow2-height = <fs_presc_medicine_pdf>-phyheight.

      wa_trow3-rr = <fs_presc_medicine_pdf>-phyresp.
      wa_trow3-spo2 = <fs_presc_medicine_pdf>-physpo2.

      wa_xml-appearance = <fs_presc_medicine_pdf>-appearance.
      wa_xml-ztemp = <fs_presc_medicine_pdf>-phytemp.

*      IF <fs_presc_medicine_pdf>-nutritiongood = 'YES'.
*        wa_xml-nutri_y = '1'.
*        wa_xml-nutri_n = '0'.
*      ELSEIF <fs_presc_medicine_pdf>-nutritiongood = 'NO'.
*        wa_xml-nutri_y = '0'.
*        wa_xml-nutri_n = '1'.
*      ENDIF.
      wa_xml-nutri_y =  <fs_presc_medicine_pdf>-nutritiongood .

      APPEND wa_trow1  TO  lt_trow1.
      APPEND wa_trow2  TO  lt_trow2.
      APPEND wa_trow3  TO  lt_trow3.
*      APPEND wa_trow4  TO  lt_trow4.
      MOVE-CORRESPONDING lt_trow1    TO wa_xml-trow1.
      MOVE-CORRESPONDING lt_trow2    TO wa_xml-trow2.
      MOVE-CORRESPONDING lt_trow3    TO wa_xml-trow3.
*      MOVE-CORRESPONDING lt_trow4    TO wa_xml-trow4.


      IF <fs_presc_medicine_pdf>-noseears = 'YES'.
        wa_row2-ear_y = 'YES'.
*        wa_row2-ear_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-noseears = 'NO'.
*        wa_row2-ear_y = '0'.
        wa_row2-ear_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-dentition = 'YES'.
        wa_row3-dent_y = 'YES'.
*        wa_row3-dent_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-dentition = 'NO'.
*        wa_row3-dent_y = '0'.
        wa_row3-dent_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-pharyngealcong = 'YES'.
        wa_row4-phar_y = 'YES'.
*        wa_row4-phar_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-pharyngealcong = 'NO'.
*        wa_row4-phar_y = '0'.
        wa_row4-phar_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-hearingnormal = 'YES'.
        wa_row5-hear_y = 'YES'.
*        wa_row5-hear_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-hearingnormal = 'NO'.
*        wa_row5-hear_y = '0'.
        wa_row5-hear_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-otoscopynormal = 'YES'.
        wa_row6-otos_y = 'YES'.
*        wa_row6-otos_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-otoscopynormal = 'NO'.
*        wa_row6-otos_y = '0'.
        wa_row6-otos_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-sinustenderness = 'YES'.
        wa_row7-sinus_y = 'YES'.
*        wa_row7-sinus_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-sinustenderness = 'NO'.
*        wa_row7-sinus_y = '0'.
        wa_row7-sinus_n = 'NO'.
      ENDIF.
      wa_row8-earsabn = <fs_presc_medicine_pdf>-abfenmt.


      IF <fs_presc_medicine_pdf>-tendernessmassesn = 'YES'.
        wa_row9-neckten_y = 'YES'.
*        wa_row9-neckten_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-tendernessmassesn = 'NO'.
*        wa_row9-neckten_y = '0'.
        wa_row9-neckten_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-trachealshift = 'YES'.
        wa_row10-trach_y = 'YES'.
*        wa_row10-trach_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-trachealshift = 'NO'.
*        wa_row10-trach_y = '0'.
        wa_row10-trach_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-jvpelevated = 'YES'.
        wa_row11-jvp_y = 'YES'.
*        wa_row11-jvp_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-jvpelevated = 'NO'.
*        wa_row11-jvp_y = '0'.
        wa_row11-jvp_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-goitre = 'YES'.
        wa_row12-goit_y = 'YES'.
*        wa_row12-goit_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-goitre = 'NO'.
*        wa_row12-goit_y = '0'.
        wa_row12-goit_n = 'NO'.
      ENDIF.

      wa_row13-neckabn = <fs_presc_medicine_pdf>-abfneck.

      IF <fs_presc_medicine_pdf>-tendernessmassesg = 'YES'.
        wa_row14-gasten_y = 'YES'.
*        wa_row14-gasten_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-tendernessmassesg = 'NO'.
*        wa_row14-gasten_y = '0'.
        wa_row14-gasten_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-bowelsounds = 'YES'.
        wa_row15-bow_y = 'YES'.
*        wa_row15-bow_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-bowelsounds = 'NO'.
*        wa_row15-bow_y = '0'.
        wa_row15-bow_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-ascites = 'YES'.
        wa_row16-ascit_y = 'YES'.
*        wa_row16-ascit_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-ascites = 'NO'.
*        wa_row16-ascit_y = '0'.
        wa_row16-ascit_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-organomegaly = 'YES'.
        wa_row17-orgn_y = 'YES'.
*        wa_row17-orgn_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-organomegaly = 'NO'.
*        wa_row17-orgn_y = '0'.
        wa_row17-orgn_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-prexam = 'YES'.
        wa_row18-pr_y = 'YES'.
*        wa_row18-pr_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-prexam = 'NO'.
*        wa_row18-pr_y = '0'.
        wa_row18-pr_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-hernias = 'YES'.
        wa_row19-hern_y = 'YES'.
*        wa_row19-hern_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-hernias = 'NO'.
*        wa_row19-hern_y = '0'.
        wa_row19-hern_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-scars = 'YES'.
        wa_row20-anys_y = 'YES'.
*        wa_row20-anys_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-scars = 'NO'.
*        wa_row20-anys_y = '0'.
        wa_row20-anys_n = 'NO'.
      ENDIF.

      wa_row21-gastroabn = <fs_presc_medicine_pdf>-abfgastrointestinal.

      IF <fs_presc_medicine_pdf>-cranialnerves = 'YES'.
        wa_row22-cran_y = 'YES'.
*        wa_row22-cran_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-cranialnerves = 'NO'.
*        wa_row22-cran_y = '0'.
        wa_row22-cran_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-ataxiatremors = 'YES'.
        wa_row23-atax_y = 'YES'.
*        wa_row23-atax_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-ataxiatremors = 'NO'.
*        wa_row23-atax_y = '0'.
        wa_row23-atax_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-symmetrical = 'YES'.
        wa_row24-dtrs_y = 'YES'.
*        wa_row24-dtrs_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-symmetrical = 'NO'.
*        wa_row24-dtrs_y = '0'.
        wa_row24-dtrs_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-superficial = 'YES'.
        wa_row25-supe_y = 'YES'.
*        wa_row25-supe_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-superficial = 'NO'.
*        wa_row25-supe_y = '0'.
        wa_row25-supe_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-sensory = 'YES'.
        wa_row26-sens_y = 'YES'.
*        wa_row26-sens_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-sensory = 'NO'.
*        wa_row26-sens_y = '0'.
        wa_row26-sens_n = 'NO'.
      ENDIF.

      IF <fs_presc_medicine_pdf>-musclepower = 'YES'.
        wa_row27-tone_y = 'YES'.
*        wa_row27-tone_n = '0'.
      ELSEIF <fs_presc_medicine_pdf>-musclepower = 'NO'.
*        wa_row27-tone_y = '0'.
        wa_row27-tone_n = 'NO'.
      ENDIF.

      wa_row28-neuroabn = <fs_presc_medicine_pdf>-abfneurologic.

      APPEND wa_row2  TO  lt_row2.
      APPEND wa_row3  TO  lt_row3.
      APPEND wa_row4  TO  lt_row4.
      APPEND wa_row5  TO  lt_row5.
      APPEND wa_row6  TO  lt_row6.
      APPEND wa_row7  TO  lt_row7.
      APPEND wa_row8  TO  lt_row8.
      APPEND wa_row9  TO  lt_row9.
      APPEND wa_row10  TO  lt_row10.
      APPEND wa_row11  TO  lt_row11.
      APPEND wa_row12  TO  lt_row12.
      APPEND wa_row13  TO  lt_row13.
      APPEND wa_row14  TO  lt_row14.
      APPEND wa_row15  TO  lt_row15.
      APPEND wa_row16  TO  lt_row16.
      APPEND wa_row17  TO  lt_row17.
      APPEND wa_row18  TO  lt_row18.
      APPEND wa_row19  TO  lt_row19.
      APPEND wa_row20  TO  lt_row20.
      APPEND wa_row21  TO  lt_row21.
      APPEND wa_row22  TO  lt_row22.
      APPEND wa_row23  TO  lt_row23.
      APPEND wa_row24  TO  lt_row24.
      APPEND wa_row25  TO  lt_row25.
      APPEND wa_row26  TO  lt_row26.
      APPEND wa_row27  TO  lt_row27.
      APPEND wa_row28  TO  lt_row28.
      MOVE-CORRESPONDING lt_row2    TO wa_xml-row2.
      MOVE-CORRESPONDING lt_row3    TO wa_xml-row3.
      MOVE-CORRESPONDING lt_row4    TO wa_xml-row4.
      MOVE-CORRESPONDING lt_row5    TO wa_xml-row5.
      MOVE-CORRESPONDING lt_row6    TO wa_xml-row6.
      MOVE-CORRESPONDING lt_row7    TO wa_xml-row7.
      MOVE-CORRESPONDING lt_row8    TO wa_xml-row8.
      MOVE-CORRESPONDING lt_row9    TO wa_xml-row9.
      MOVE-CORRESPONDING lt_row10   TO wa_xml-row10.
      MOVE-CORRESPONDING lt_row11   TO wa_xml-row11.
      MOVE-CORRESPONDING lt_row12   TO wa_xml-row12.
      MOVE-CORRESPONDING lt_row13   TO wa_xml-row13.
      MOVE-CORRESPONDING lt_row14   TO wa_xml-row14.
      MOVE-CORRESPONDING lt_row15   TO wa_xml-row15.
      MOVE-CORRESPONDING lt_row16   TO wa_xml-row16.
      MOVE-CORRESPONDING lt_row17   TO wa_xml-row17.
      MOVE-CORRESPONDING lt_row18   TO wa_xml-row18.
      MOVE-CORRESPONDING lt_row19   TO wa_xml-row19.
      MOVE-CORRESPONDING lt_row20   TO wa_xml-row20.
      MOVE-CORRESPONDING lt_row21   TO wa_xml-row21.
      MOVE-CORRESPONDING lt_row22   TO wa_xml-row22.
      MOVE-CORRESPONDING lt_row23   TO wa_xml-row23.
      MOVE-CORRESPONDING lt_row24   TO wa_xml-row24.
      MOVE-CORRESPONDING lt_row25   TO wa_xml-row25.
      MOVE-CORRESPONDING lt_row26   TO wa_xml-row26.
      MOVE-CORRESPONDING lt_row27   TO wa_xml-row27.
      MOVE-CORRESPONDING lt_row28   TO wa_xml-row28.
*
      IF <fs_presc_medicine_pdf>-conjunctivaepink = 'YES'.
        wa_rrow2-conj_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-conjunctivaepink = 'NO'.
        wa_rrow2-conj_y = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-ptosisabsent = 'YES'.
        wa_rrow3-ptos_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-ptosisabsent = 'NO'.
        wa_rrow3-ptos_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-perrla = 'YES'.
        wa_rrow4-perr_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-perrla = 'NO'.
        wa_rrow4-perr_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-jaundice = 'YES'.
        wa_rrow5-jaun_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-jaundice = 'NO'.
        wa_rrow5-jaun_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-noavnicking = 'YES'.
        wa_rrow6-fund_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-noavnicking = 'NO'.
        wa_rrow6-fund_n = 'NO'.
      ENDIF.
      wa_rrow7-eyeabn = <fs_presc_medicine_pdf>-abfeyes.
      IF <fs_presc_medicine_pdf>-respiratory = 'YES'.
        wa_rrow8-resp_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-respiratory = 'NO'.
        wa_rrow8-resp_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-palpationresp = 'YES'.
        wa_rrow9-palp_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-palpationresp = 'NO'.
        wa_rrow9-palp_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-percussion = 'YES'.
        wa_rrow10-prec_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-percussion = 'NO'.
        wa_rrow10-prec_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-breathsounds = 'YES'.
        wa_rrow11-brth_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-breathsounds = 'NO'.
        wa_rrow11-brth_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-adventitioussounds = 'YES'.
        wa_rrow12-advn_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-adventitioussounds = 'NO'.
        wa_rrow12-advn_n = 'NO'.
      ENDIF.
      wa_rrow13-respabn = <fs_presc_medicine_pdf>-abfrespiratory.
      IF <fs_presc_medicine_pdf>-gait = 'YES'.
        wa_rrow14-gait_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-gait = 'NO'.
        wa_rrow14-gait_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-cyanosis = 'YES'.
        wa_rrow15-club_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-cyanosis = 'NO'.
        wa_rrow15-club_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-swelling = 'YES'.
        wa_rrow16-swel_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-swelling = 'NO'.
        wa_rrow16-swel_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-romnormal = 'YES'.
        wa_rrow17-rom_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-romnormal = 'NO'.
        wa_rrow17-rom_n = 'NO'.
      ENDIF.
      wa_rrow18-musabn = <fs_presc_medicine_pdf>-abfmusculoskeletal.
      IF <fs_presc_medicine_pdf>-peripheral = 'YES'.
        wa_rrow19-peri_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-peripheral = 'NO'.
        wa_rrow19-peri_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-bruits = 'YES'.
        wa_rrow20-arte_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-bruits = 'NO'.
        wa_rrow20-arte_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-precordial = 'YES'.
        wa_rrow21-cord_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-precordial = 'NO'.
        wa_rrow21-cord_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-heartsoundsn = 'YES'.
        wa_rrow22-heart_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-heartsoundsn = 'NO'.
        wa_rrow22-heart_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-murmursclicks = 'YES'.
        wa_rrow23-murm_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-murmursclicks = 'NO'.
        wa_rrow23-murm_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-eheartsounds = 'YES'.
        wa_rrow24-ext_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-eheartsounds = 'NO'.
        wa_rrow24-ext_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-varicoseveins = 'YES'.
        wa_rrow25-vein_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-varicoseveins = 'NO'.
        wa_rrow25-vein_n = 'NO'.
      ENDIF.
      wa_rrow26-cardioabn = <fs_presc_medicine_pdf>-abfcardiovascular.
      IF <fs_presc_medicine_pdf>-consciousalert = 'YES'.
        wa_rrow27-cons_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-consciousalert = 'NO'.
        wa_rrow27-cons_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-orientedtpp = 'YES'.
        wa_rrow28-orie_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-orientedtpp = 'NO'.
        wa_rrow28-orie_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-memoryintact = 'YES'.
        wa_rrow29-memo_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-memoryintact = 'NO'.
        wa_rrow29-memo_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-appropriateaffect = 'YES'.
        wa_rrow30-afct_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-appropriateaffect = 'NO'.
        wa_rrow30-afct_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-moodeuthymic = 'YES'.
        wa_rrow31-mood_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-moodeuthymic = 'NO'.
        wa_rrow31-mood_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-judgmentinsight = 'YES'.
        wa_rrow32-judg_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-judgmentinsight = 'NO'.
        wa_rrow32-judg_n = 'NO'.
      ENDIF.
      wa_rrow33-psychiabn = <fs_presc_medicine_pdf>-abfpsychiatric.



      APPEND wa_rrow2  TO  lt_rrow2.
      APPEND wa_rrow3  TO  lt_rrow3.
      APPEND wa_rrow4  TO  lt_rrow4.
      APPEND wa_rrow5  TO  lt_rrow5.
      APPEND wa_rrow6  TO  lt_rrow6.
      APPEND wa_rrow7  TO  lt_rrow7.
      APPEND wa_rrow8  TO  lt_rrow8.
      APPEND wa_rrow9  TO  lt_rrow9.
      APPEND wa_rrow10  TO  lt_rrow10.
      APPEND wa_rrow11  TO  lt_rrow11.
      APPEND wa_rrow12  TO  lt_rrow12.
      APPEND wa_rrow13  TO  lt_rrow13.
      APPEND wa_rrow14  TO  lt_rrow14.
      APPEND wa_rrow15  TO  lt_rrow15.
      APPEND wa_rrow16  TO  lt_rrow16.
      APPEND wa_rrow17  TO  lt_rrow17.
      APPEND wa_rrow18  TO  lt_rrow18.
      APPEND wa_rrow19  TO  lt_rrow19.
      APPEND wa_rrow20  TO  lt_rrow20.
      APPEND wa_rrow21  TO  lt_rrow21.
      APPEND wa_rrow22  TO  lt_rrow22.
      APPEND wa_rrow23  TO  lt_rrow23.
      APPEND wa_rrow24  TO  lt_rrow24.
      APPEND wa_rrow25  TO  lt_rrow25.
      APPEND wa_rrow26  TO  lt_rrow26.
      APPEND wa_rrow27  TO  lt_rrow27.
      APPEND wa_rrow28  TO  lt_rrow28.
      APPEND wa_rrow29  TO  lt_rrow29.
      APPEND wa_rrow30  TO  lt_rrow30.
      APPEND wa_rrow31  TO  lt_rrow31.
      APPEND wa_rrow32  TO  lt_rrow32.
      APPEND wa_rrow33  TO  lt_rrow33.


      MOVE-CORRESPONDING lt_rrow2    TO wa_xml-rrow2.
      MOVE-CORRESPONDING lt_rrow3    TO wa_xml-rrow3.
      MOVE-CORRESPONDING lt_rrow4    TO wa_xml-rrow4.
      MOVE-CORRESPONDING lt_rrow5    TO wa_xml-rrow5.
      MOVE-CORRESPONDING lt_rrow6    TO wa_xml-rrow6.
      MOVE-CORRESPONDING lt_rrow7    TO wa_xml-rrow7.
      MOVE-CORRESPONDING lt_rrow8    TO wa_xml-rrow8.
      MOVE-CORRESPONDING lt_rrow9    TO wa_xml-rrow9.
      MOVE-CORRESPONDING lt_rrow10    TO wa_xml-rrow10.
      MOVE-CORRESPONDING lt_rrow11    TO wa_xml-rrow11.
      MOVE-CORRESPONDING lt_rrow12    TO wa_xml-rrow12.
      MOVE-CORRESPONDING lt_rrow13    TO wa_xml-rrow13.
      MOVE-CORRESPONDING lt_rrow14    TO wa_xml-rrow14.
      MOVE-CORRESPONDING lt_rrow15    TO wa_xml-rrow15.
      MOVE-CORRESPONDING lt_rrow16    TO wa_xml-rrow16.
      MOVE-CORRESPONDING lt_rrow17    TO wa_xml-rrow17.
      MOVE-CORRESPONDING lt_rrow18    TO wa_xml-rrow18.
      MOVE-CORRESPONDING lt_rrow19    TO wa_xml-rrow19.
      MOVE-CORRESPONDING lt_rrow20    TO wa_xml-rrow20.
      MOVE-CORRESPONDING lt_rrow21    TO wa_xml-rrow21.
      MOVE-CORRESPONDING lt_rrow22    TO wa_xml-rrow22.
      MOVE-CORRESPONDING lt_rrow23    TO wa_xml-rrow23.
      MOVE-CORRESPONDING lt_rrow24    TO wa_xml-rrow24.
      MOVE-CORRESPONDING lt_rrow25    TO wa_xml-rrow25.
      MOVE-CORRESPONDING lt_rrow26    TO wa_xml-rrow26.
      MOVE-CORRESPONDING lt_rrow27    TO wa_xml-rrow27.
      MOVE-CORRESPONDING lt_rrow28    TO wa_xml-rrow28.
      MOVE-CORRESPONDING lt_rrow29    TO wa_xml-rrow29.
      MOVE-CORRESPONDING lt_rrow30    TO wa_xml-rrow30.
      MOVE-CORRESPONDING lt_rrow31    TO wa_xml-rrow31.
      MOVE-CORRESPONDING lt_rrow32    TO wa_xml-rrow32.
      MOVE-CORRESPONDING lt_rrow33    TO wa_xml-rrow33.



      IF <fs_presc_medicine_pdf>-rashesulcers = 'YES'.
        wa_lrow2-rash_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-rashesulcers = 'NO'.
        wa_lrow2-rash_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-palpationskin = 'YES'.
        wa_lrow3-skpal_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-palpationskin = 'NO'.
        wa_lrow3-skpal_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-turgorreduced = 'YES'.
        wa_lrow4-turg_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-turgorreduced = 'NO'.
        wa_lrow4-turg_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-tendernessskin = 'YES'.
        wa_lrow5-warm_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-tendernessskin = 'NO'.
        wa_lrow5-warm_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-edema = 'YES'.
        wa_lrow6-edem_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-edema = 'NO'.
        wa_lrow6-edem_n = 'NO'.
      ENDIF.
      wa_lrow7-skinabn = <fs_presc_medicine_pdf>-abfskin.
      IF <fs_presc_medicine_pdf>-breasts = 'YES'.
        wa_lrow8-brst_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-breasts = 'NO'.
        wa_lrow8-brst_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-shapepalpation = 'YES'.
        wa_lrow9-shpe_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-shapepalpation = 'NO'.
        wa_lrow9-shpe_n = 'NO'.
      ENDIF.
      wa_lrow10-chestabn = <fs_presc_medicine_pdf>-abfchest.

      APPEND wa_lrow2  TO  lt_lrow2.
      APPEND wa_lrow3  TO  lt_lrow3.
      APPEND wa_lrow4  TO  lt_lrow4.
      APPEND wa_lrow5  TO  lt_lrow5.
      APPEND wa_lrow6  TO  lt_lrow6.
      APPEND wa_lrow7  TO  lt_lrow7.
      APPEND wa_lrow8  TO  lt_lrow8.
      APPEND wa_lrow9  TO  lt_lrow9.
      APPEND wa_lrow10  TO  lt_lrow10.

      MOVE-CORRESPONDING lt_lrow2    TO wa_xml-lrow2.
      MOVE-CORRESPONDING lt_lrow3    TO wa_xml-lrow3.
      MOVE-CORRESPONDING lt_lrow4    TO wa_xml-lrow4.
      MOVE-CORRESPONDING lt_lrow5    TO wa_xml-lrow5.
      MOVE-CORRESPONDING lt_lrow6    TO wa_xml-lrow6.
      MOVE-CORRESPONDING lt_lrow7    TO wa_xml-lrow7.
      MOVE-CORRESPONDING lt_lrow8    TO wa_xml-lrow8.
      MOVE-CORRESPONDING lt_lrow9    TO wa_xml-lrow9.
      MOVE-CORRESPONDING lt_lrow10   TO wa_xml-lrow10.

      IF <fs_presc_medicine_pdf>-cervicallap = 'YES'.
        wa_srow2-cerv_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-cervicallap = 'NO'.
        wa_srow2-cerv_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-axillarylap = 'YES'.
        wa_srow3-axil_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-axillarylap = 'NO'.
        wa_srow3-axil_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-inguinallap = 'YES'.
        wa_srow4-ingu_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-inguinallap = 'NO'.
        wa_srow4-ingu_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-epitrochlearlap = 'YES'.
        wa_srow5-epit_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-epitrochlearlap = 'NO'.
        wa_srow5-epit_n = 'NO'.
      ENDIF.
      IF <fs_presc_medicine_pdf>-waldeyersring = 'YES'.
        wa_srow6-ring_y = 'YES'.
      ELSEIF <fs_presc_medicine_pdf>-waldeyersring = 'NO'.
        wa_srow6-ring_n = 'NO'.
      ENDIF.
      wa_srow7-lymphabn = <fs_presc_medicine_pdf>-abflymphatics.

      APPEND wa_srow2  TO  lt_srow2.
      APPEND wa_srow3  TO  lt_srow3.
      APPEND wa_srow4  TO  lt_srow4.
      APPEND wa_srow5  TO  lt_srow5.
      APPEND wa_srow6  TO  lt_srow6.
      APPEND wa_srow7  TO  lt_srow7.

      MOVE-CORRESPONDING lt_srow2    TO wa_xml-srow2.
      MOVE-CORRESPONDING lt_srow3    TO wa_xml-srow3.
      MOVE-CORRESPONDING lt_srow4    TO wa_xml-srow4.
      MOVE-CORRESPONDING lt_srow5    TO wa_xml-srow5.
      MOVE-CORRESPONDING lt_srow6    TO wa_xml-srow6.
      MOVE-CORRESPONDING lt_srow7    TO wa_xml-srow7.

*      wa_xml-earsabn = <fs_presc_medicine_pdf>-Abfenmt.
*      wa_xml-neckabn = <fs_presc_medicine_pdf>-Abfneck.
*      wa_xml-gastroabn = <fs_presc_medicine_pdf>-Abfgastrointestinal.
*      wa_xml-neuroabn = <fs_presc_medicine_pdf>-Abfneurologic.
*      wa_xml-eyeabn = <fs_presc_medicine_pdf>-Abfeyes.
*      wa_xml-respabn = <fs_presc_medicine_pdf>-Abfrespiratory.
*      wa_xml-musabn = <fs_presc_medicine_pdf>-AbfmusculoSkeletal.
*      wa_xml-cardioabn = <fs_presc_medicine_pdf>-AbfcardioVascular.
*      wa_xml-psychiabn = <fs_presc_medicine_pdf>-Abfpsychiatric.
*      wa_xml-skinabn = <fs_presc_medicine_pdf>-Abfskin.
*      wa_xml-chestabn = <fs_presc_medicine_pdf>-Abfchest.
*      wa_xml-lymphabn = <fs_presc_medicine_pdf>-Abflymphatics.
      wa_xml-prodiago = <fs_presc_medicine_pdf>-diagnosis.
      wa_xml-inv_plan = <fs_presc_medicine_pdf>-investigation.

      SORT : it_med BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_med ASSIGNING FIELD-SYMBOL(<fs_presc_med>) .
        CONCATENATE <fs_presc_med>-medcinname '(' <fs_presc_med>-productstatus  ')' INTO wa_med_row-medi_name SEPARATED BY space.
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
          CONCATENATE wa_med_row-medi_name ':' <fs_presc_med>-note INTO wa_note-notevalue SEPARATED BY space.
          APPEND wa_note TO it_note.
          CLEAR:  wa_note.
        ENDIF.
        APPEND wa_med_row  TO  lt_med_row.
      ENDLOOP.
      MOVE-CORRESPONDING lt_med_row    TO wa_xml-med_row.
      MOVE-CORRESPONDING it_note TO wa_xml-note.

      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_medicine_pdf>-zcreatedby INTO @DATA(user_details).
      IF user_details IS NOT INITIAL.
        DATA lv_doctorid TYPE c LENGTH 10.
        lv_doctorid = user_details-doctorid.
        SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doctorid
      INTO @DATA(doc_details).
      ENDIF.



*      wa_xml-remarks = <fs_presc_medicine_pdf>-remarks.
      wa_xml-ifoth = <fs_presc_medicine_pdf>-others.
      wa_xml-followdate = <fs_presc_medicine_pdf>-followdate.

      wa_xml-docname_f = doc_details-doctorname.
      wa_xml-degree = doc_details-doctordegree.
      wa_xml-reg_no = doc_details-doctorreg.

      wa_xml-main_treat = <fs_presc_medicine_pdf>-medadvice.

      IF <fs_presc_medicine_pdf>-hospitalization = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
*        wa_xml-elos = <fs_presc_medicine_pdf>-elos.
      ELSEIF <fs_presc_medicine_pdf>-hospitalization = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.

      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid EQ @<fs_presc_medicine_pdf>-zcreatedby INTO @wa_xml-signature.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_doc_gp_medicine SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
                                         THEN 'ZHIMS_DOC_GP_MEDICINE'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_GENERAL_MEDICINE' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_GP_MEDICINE' ).

          CLEAR lv_endpoint1.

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

*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_GP_MEDICINE/templates/ZHIMS_DOC_GP_MEDICINE' ).

          CLEAR lv_endpoint2.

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

      <fs_presc_medicine_pdf>-attachment = lv_pdf.
      <fs_presc_medicine_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_presc_medicine_pdf>-opdbill  '.PDF' INTO <fs_presc_medicine_pdf>-filename.


*      MODIFY it_presc_nephro FROM <fs_presc_nephro_pdf> TRANSPORTING attachment mimetype filename WHERE zuid EQ <fs_presc_nephro_pdf>-zuid.
*      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*      ENTITY ZhimsIPrescNephro
*      UPDATE FIELDS ( attachment mimetype filename  )
*      WITH CORRESPONDING #( it_presc_nephro )
*      REPORTED DATA(report_pdf)
*      FAILED DATA(failed_pdf).

      MODIFY ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
      ENTITY zhimsiprescmedicine
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_presc_medicine )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
      ENTITY zhimsiprescmedicine
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
    ENTITY zhimsiprescmedicine ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).

      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
      ENTITY zhimsiprescmedicine
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phyresp physpo2 phytemp phyheight phyweight phyhr
                      painscore painscreening )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname       = ls_pat_detl-patientname
                      gender            = ls_pat_detl-gender
                      patientid         = ls_pat_detl-patientid
                      opddate           = ls_pat_detl-opddate
                      doctorname        = ls_pat_detl-doctorname
                      doctorid          = ls_pat_detl-doctorid
                      painscreening     = pain_screen
                      painscore         = ls_nur_detl-painscore
                      age               = ls_pat_detl-age
                      ageunit           = ls_pat_detl-age_unit
                      payername         = ls_pat_detl-payername
                      phyhr             =  ls_nur_detl-pulse
                      phybp             =  ls_nur_detl-bodypres
                      phytemp           =  ls_nur_detl-bodytemp
                      phyresp           =  ls_nur_detl-resprate

                      physpo2           =  ls_nur_detl-spo2

                      phypulse          =  ls_nur_detl-pulse
                      phyheight          =  ls_nur_detl-height
                      phyweight          =  ls_nur_detl-weight
*                      phy_rhythm       =  ls_nur_detl-resprate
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

                      physpo2           = if_abap_behv=>mk-on

                      phypulse          = if_abap_behv=>mk-on
                      phyhr             = if_abap_behv=>mk-on
                      phyheight         = if_abap_behv=>mk-on
                      phyweight         = if_abap_behv=>mk-on

                       ) ) ).
      CLEAR : ls_nur_detl, ls_pat_detl.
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
    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
      ENTITY zhimsiprescmedicine ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
      ENTITY zhimsiprescmedicine
      UPDATE FIELDS ( fdate )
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
    SELECT opdbill, slno, zuid FROM zgmed_pres_meddt
     FOR ALL ENTRIES IN @entities
     WHERE opdbill = @entities-opdbill
     AND zuid = @entities-zuid
      INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_s TYPE zopd_doc_ser-slno. ""added by ashwini
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zgmed_pres_med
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

        IF lt_tab IS NOT INITIAL. ""added by ashwini on 08/11/2025
          ls_item-slno = lv_itemno. ""added by ashwini
        ELSE . ""added by ashwini
          lv_s = lv_s + 1 . ""added by ashwini
          ls_item-slno = lv_s. ""added by ashwini
        ENDIF.  ""added by ashwini

        " ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_gm_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

*  METHOD Set_Data. """"Added by Ashwini on 07/11/2025 """""""
*
*
*  ENDMETHOD.
  METHOD set_data.

    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE  ""zopd_i_cardio_thoracic
    ENTITY zhimsiprescmedicine
    ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zmedicine_pres """zopd_card_thaor ,zmedicine_pres_d
        WHERE patientid = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

***-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE """zopd_i_cardio_thoracic
        ENTITY zhimsiprescmedicine BY \_med """zopd_i_cardio_thoracic
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zgmed_pres_med """zopd_card_th_med , zgmed_pres_meddt
         WHERE opd_bill = @ls_card-opd_bill
         INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.
*---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_presc_medicine  IN LOCAL MODE ""zopd_i_cardio_thoracic
           ENTITY zhimsiprescmedicine ""zopd_i_cardio_thoracic
          UPDATE FIELDS ( chiefcomp histprestillness painscreening painscore painmanage medhist famhist sochist currmed phypulse phyhr phybp phyresp physpo2
                           phytemp phyheight  phyweight  nutritiongood  appearance  conjunctivaepink ptosisabsent perrla  jaundice noavnicking  abfeyes
                           noseears  dentition pharyngealcong  hearingnormal  otoscopynormal sinustenderness   abfenmt  respiratory  palpationresp  percussion
                           breathsounds adventitioussounds  abfrespiratory   tendernessmassesn  trachealshift jvpelevated goitre abfneck  gait    cyanosis
                           swelling  romnormal abfmusculoskeletal  tendernessmassesg   bowelsounds ascites  organomegaly prexam  hernias  scars  abfgastrointestinal
                           peripheral  bruits   precordial  heartsoundsn murmursclicks eheartsounds varicoseveins abfcardiovascular cranialnerves   ataxiatremors
                           symmetrical superficial  sensory  musclepower abfneurologic  consciousalert orientedtpp  memoryintact  appropriateaffect moodeuthymic
                           judgmentinsight  abfpsychiatric  rashesulcers palpationskin turgorreduced tendernessskin edema  abfskin  cervicallap axillarylap
                           inguinallap  epitrochlearlap  waldeyersring  abflymphatics breasts shapepalpation abfchest diagnosis investigation medadvice hospitalization
                           elos  remarks  allergy others followdate fdate )

*
           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           chiefcomp         = ls_card-chief_comp
                           histprestillness  = ls_card-hist_prest_illness
                           painscreening     = ls_card-painscreening
                           painscore         = ls_card-painscore
                           painmanage        = ls_card-painmanage
                           medhist           = ls_card-med_hist
                           famhist           = ls_card-fam_hist
                           sochist           = ls_card-soc_hist
                           currmed           = ls_card-curr_med
                           phypulse          = ls_card-phy_pulse
                           phyhr             = ls_card-phy_hr
                           phybp             = ls_card-phy_bp
                           phyresp           = ls_card-phy_resp
                           physpo2           = ls_card-phy_spo2
                           phytemp           = ls_card-phy_temp
                           phyheight         = ls_card-phy_height
                           phyweight         = ls_card-phy_weight
                           nutritiongood     = ls_card-nutrition_good
                           appearance        = ls_card-appearance
                           conjunctivaepink  = ls_card-conjunctivae_pink
                           ptosisabsent      = ls_card-ptosis_absent
                           perrla            = ls_card-perrla
                           jaundice          = ls_card-jaundice
                           noavnicking       = ls_card-no_av_nicking
                           abfeyes           = ls_card-abfeyes
                           noseears          = ls_card-noseears
                           dentition         = ls_card-dentition
                           pharyngealcong    = ls_card-pharyngeal_cong
                           hearingnormal     = ls_card-hearing_normal
                           otoscopynormal    = ls_card-otoscopy_normal
                           sinustenderness   = ls_card-sinus_tenderness
                           abfenmt           = ls_card-abfenmt
                           respiratory       = ls_card-respiratory
                           palpationresp     = ls_card-palpation_resp
                           percussion        = ls_card-percussion
                           breathsounds      = ls_card-breath_sounds
                           adventitioussounds = ls_card-adventitious_sounds
                           abfrespiratory     = ls_card-abfrespiratory
                           tendernessmassesn  = ls_card-tenderness_massesn
                           trachealshift      = ls_card-tracheal_shift
                           jvpelevated        = ls_card-jvp_elevated
                           goitre             = ls_card-goitre
                           abfneck            = ls_card-abfneck
                           gait               = ls_card-gait
                           cyanosis            = ls_card-cyanosis
                           swelling            = ls_card-swelling
                           romnormal           = ls_card-rom_normal
                           abfmusculoskeletal  = ls_card-abfmusculo_skeletal
                           tendernessmassesg   = ls_card-tenderness_massesg
                           bowelsounds         = ls_card-bowel_sounds
                           ascites             = ls_card-ascites
                           organomegaly        = ls_card-organomegaly
                           prexam              = ls_card-pr_exam
                           hernias             = ls_card-hernias
                           scars               = ls_card-scars
                           abfgastrointestinal = ls_card-abfgastrointestinal
                           peripheral          = ls_card-peripheral
                           bruits              = ls_card-bruits
                          precordial          = ls_card-precordial
                          heartsoundsn        = ls_card-heart_soundsn
                          murmursclicks       = ls_card-murmurs_clicks
                          eheartsounds        = ls_card-eheart_sounds
                          varicoseveins      = ls_card-varicose_veins
                         abfcardiovascular   = ls_card-abfcardio_vascular
                          cranialnerves       = ls_card-cranial_nerves
                         ataxiatremors        = ls_card-ataxia_tremors
                          symmetrical          = ls_card-symmetrical
                          superficial         = ls_card-superficial
                          sensory             = ls_card-sensory
                          musclepower         = ls_card-muscle_power
                          abfneurologic       = ls_card-abfneurologic
                          consciousalert      = ls_card-conscious_alert
                           orientedtpp         = ls_card-oriented_tpp
                           memoryintact        = ls_card-memory_intact
                           appropriateaffect   = ls_card-appropriate_affect
                           moodeuthymic        = ls_card-mood_euthymic
                           judgmentinsight     = ls_card-judgment_insight
                           abfpsychiatric      = ls_card-abfpsychiatric
                           rashesulcers        = ls_card-rashes_ulcers
                           palpationskin       = ls_card-palpation_skin
                           turgorreduced       = ls_card-turgor_reduced
                           tendernessskin      = ls_card-tenderness_skin
                           edema               = ls_card-edema
                           abfskin             = ls_card-abfskin
                           cervicallap         = ls_card-cervical_lap
                           axillarylap         = ls_card-axillary_lap
                           inguinallap         = ls_card-inguinal_lap
                           epitrochlearlap     = ls_card-epitrochlear_lap
                           waldeyersring       = ls_card-waldeyers_ring
                           abflymphatics       = ls_card-abflymphatics
                           breasts             = ls_card-breasts
                           shapepalpation      = ls_card-shape_palpation
                           abfchest            = ls_card-abfchest
                           diagnosis           = ls_card-diagnosis
                           investigation       = ls_card-investigation
                           medadvice           = ls_card-med_advice
                           hospitalization     = ls_card-hospitalization
                           elos                = ls_card-elos
                           remarks             = ls_card-remarks
                           allergy             = ls_card-allergy
                           others              = ls_card-others
                          followdate           = ls_card-followdate
                          fdate                = ls_card-fdate


*                           zexamfemoartnorm = ls_card-zexam_femo_art_norm
*                           zexampeadpulnorm = ls_card-zexam_pead_pul_norm
*                           zexamextperinorm = ls_card-zexam_ext_peri_norm
*                           zcardabnrmfnd    = ls_card-zcard_abnrm_fnd
*                           zresparenorm     = ls_card-zresp_are_norm
*                           zrespaolnorm     = ls_card-zresp_aol_norm
*                           zrespabnrmfnd    = ls_card-zresp_abnrm_fnd
*                           zgasaswom        = ls_card-zgas_aswom
*                           zgasnhep         = ls_card-zgas_nhep
*                           zgasgn           = ls_card-zgas_gn
*                           zgasabnrmfnd     = ls_card-zgas_abnrm_fnd
*                           zneumn           = ls_card-zneu_mn
*                           zneuotpp         = ls_card-zneu_otpp
*                           zneuabnrmfnd     = ls_card-zneu_abnrm_fnd
*                           zprodia          = ls_card-zpro_dia
*                           ztreatinvpln     = ls_card-ztreat_inv_pln
*                           ztreathosp       = ls_card-ztreat_hosp
*                           ztreatextmlen    = ls_card-ztreat_extm_len
*                           remarks          = ls_card-remarks
*                           ifother          = ls_card-ifother
*                           followdate       = ls_card-followdate
*
*
                      %control  = VALUE #(
                      chiefcomp = if_abap_behv=>mk-on
                      histprestillness  = if_abap_behv=>mk-on
                      painscreening      = if_abap_behv=>mk-on
                      painscore    = if_abap_behv=>mk-on
                      painmanage = if_abap_behv=>mk-on
                      medhist = if_abap_behv=>mk-on
                      famhist   = if_abap_behv=>mk-on
                      sochist  = if_abap_behv=>mk-on
                      currmed   = if_abap_behv=>mk-on
                      phypulse  = if_abap_behv=>mk-on
                      phyhr      = if_abap_behv=>mk-on
                      phybp     = if_abap_behv=>mk-on
                      phyresp = if_abap_behv=>mk-on
                      physpo2 = if_abap_behv=>mk-on
                      phytemp   = if_abap_behv=>mk-on
                      phyheight   = if_abap_behv=>mk-on
                      phyweight    = if_abap_behv=>mk-on
                     nutritiongood   = if_abap_behv=>mk-on
                     appearance      = if_abap_behv=>mk-on
                     conjunctivaepink  = if_abap_behv=>mk-on
                     ptosisabsent    = if_abap_behv=>mk-on
                     perrla      = if_abap_behv=>mk-on
                     jaundice   = if_abap_behv=>mk-on
                     noavnicking  = if_abap_behv=>mk-on
                      abfeyes    = if_abap_behv=>mk-on
                      noseears   = if_abap_behv=>mk-on
                     dentition  = if_abap_behv=>mk-on
                     pharyngealcong = if_abap_behv=>mk-on
                     hearingnormal  = if_abap_behv=>mk-on
                     otoscopynormal  = if_abap_behv=>mk-on
                     sinustenderness  = if_abap_behv=>mk-on
                     abfenmt     = if_abap_behv=>mk-on
                     respiratory  = if_abap_behv=>mk-on
                     palpationresp = if_abap_behv=>mk-on
                     percussion  = if_abap_behv=>mk-on
                     breathsounds = if_abap_behv=>mk-on
                   adventitioussounds = if_abap_behv=>mk-on
                   abfrespiratory = if_abap_behv=>mk-on
                   tendernessmassesn = if_abap_behv=>mk-on
                   trachealshift    = if_abap_behv=>mk-on
                   jvpelevated     = if_abap_behv=>mk-on
                   goitre        = if_abap_behv=>mk-on
                  abfneck     = if_abap_behv=>mk-on
                  gait         = if_abap_behv=>mk-on
cyanosis                = if_abap_behv=>mk-on
swelling                = if_abap_behv=>mk-on
romnormal               = if_abap_behv=>mk-on
abfmusculoskeletal      = if_abap_behv=>mk-on
tendernessmassesg       = if_abap_behv=>mk-on
bowelsounds             = if_abap_behv=>mk-on
ascites                 = if_abap_behv=>mk-on
organomegaly            = if_abap_behv=>mk-on
prexam                  = if_abap_behv=>mk-on
hernias                 = if_abap_behv=>mk-on
scars                   = if_abap_behv=>mk-on
abfgastrointestinal     = if_abap_behv=>mk-on
peripheral              = if_abap_behv=>mk-on
bruits                  = if_abap_behv=>mk-on
precordial              = if_abap_behv=>mk-on
heartsoundsn            = if_abap_behv=>mk-on
murmursclicks           = if_abap_behv=>mk-on
eheartsounds            = if_abap_behv=>mk-on
varicoseveins           = if_abap_behv=>mk-on
abfcardiovascular       = if_abap_behv=>mk-on
cranialnerves           = if_abap_behv=>mk-on
ataxiatremors           = if_abap_behv=>mk-on
symmetrical             = if_abap_behv=>mk-on
superficial             = if_abap_behv=>mk-on
sensory                 = if_abap_behv=>mk-on
musclepower             = if_abap_behv=>mk-on
abfneurologic           = if_abap_behv=>mk-on
consciousalert          = if_abap_behv=>mk-on
orientedtpp             = if_abap_behv=>mk-on
memoryintact            = if_abap_behv=>mk-on
appropriateaffect       = if_abap_behv=>mk-on
moodeuthymic            = if_abap_behv=>mk-on
judgmentinsight         = if_abap_behv=>mk-on
abfpsychiatric          = if_abap_behv=>mk-on
rashesulcers            = if_abap_behv=>mk-on
palpationskin           = if_abap_behv=>mk-on
turgorreduced           = if_abap_behv=>mk-on
tendernessskin          = if_abap_behv=>mk-on
edema                   = if_abap_behv=>mk-on
abfskin                 = if_abap_behv=>mk-on
cervicallap             = if_abap_behv=>mk-on
axillarylap             = if_abap_behv=>mk-on
inguinallap             = if_abap_behv=>mk-on
epitrochlearlap         = if_abap_behv=>mk-on
waldeyersring           = if_abap_behv=>mk-on
abflymphatics           = if_abap_behv=>mk-on
breasts                 = if_abap_behv=>mk-on
shapepalpation          = if_abap_behv=>mk-on
abfchest                = if_abap_behv=>mk-on
diagnosis               = if_abap_behv=>mk-on
investigation           = if_abap_behv=>mk-on
medadvice               = if_abap_behv=>mk-on
hospitalization         = if_abap_behv=>mk-on
elos                    = if_abap_behv=>mk-on
remarks                 = if_abap_behv=>mk-on
allergy                 = if_abap_behv=>mk-on
others                  = if_abap_behv=>mk-on
followdate              = if_abap_behv=>mk-on
fdate                   = if_abap_behv=>mk-on
*attachment              = if_abap_behv=>mk-on
*mimetype                = if_abap_behv=>mk-on
*filename                = if_abap_behv=>mk-on


*
*                           zchiefcomp       = if_abap_behv=>mk-on
*                           zhistprstill     = if_abap_behv=>mk-on
*                           zallergy         = if_abap_behv=>mk-on
*                           zpainscrn        = if_abap_behv=>mk-on
*                           zpainscore       = if_abap_behv=>mk-on
*                           zpainmngt        = if_abap_behv=>mk-on
*                           zpastmedhist     = if_abap_behv=>mk-on
*                           zfamilyhist      = if_abap_behv=>mk-on
*                           zsocialhist      = if_abap_behv=>mk-on
*                           zcurrmedi        = if_abap_behv=>mk-on
*                           zgapdeve         = if_abap_behv=>mk-on
*                           zgapnutri        = if_abap_behv=>mk-on
*                           zgapothers       = if_abap_behv=>mk-on
*                           zcardpalhrtnorm  = if_abap_behv=>mk-on
*                           zcadraushrtnorm  = if_abap_behv=>mk-on
*                           zcardmeabpnorm   = if_abap_behv=>mk-on
*                           zexamcaroartnorm = if_abap_behv=>mk-on
*                           zexamabdoaornorm = if_abap_behv=>mk-on
*                           zexamfemoartnorm = if_abap_behv=>mk-on
*                           zexampeadpulnorm = if_abap_behv=>mk-on
*                           zexamextperinorm = if_abap_behv=>mk-on
*                           zcardabnrmfnd    = if_abap_behv=>mk-on
*                           zresparenorm     = if_abap_behv=>mk-on
*                           zrespaolnorm     = if_abap_behv=>mk-on
*                           zrespabnrmfnd    = if_abap_behv=>mk-on
*                           zgasaswom        = if_abap_behv=>mk-on
*                           zgasnhep         = if_abap_behv=>mk-on
*                           zgasgn           = if_abap_behv=>mk-on
*                           zgasabnrmfnd     = if_abap_behv=>mk-on
*                           zneumn           = if_abap_behv=>mk-on
*                           zneuotpp         = if_abap_behv=>mk-on
*                           zneuabnrmfnd     = if_abap_behv=>mk-on
*                           zprodia          = if_abap_behv=>mk-on
*                           ztreatinvpln     = if_abap_behv=>mk-on
*                           ztreathosp       = if_abap_behv=>mk-on
*                           ztreatextmlen    = if_abap_behv=>mk-on
*                           remarks          = if_abap_behv=>mk-on
*                           ifother          = if_abap_behv=>mk-on
*                           followdate       = if_abap_behv=>mk-on
*
                            ) ) ).
**-----------------------------WORKING CODE -------------------------------------------*
*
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



        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
          ENTITY zhimsiprescmedicine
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

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_medicine.
    DATA reported_patient LIKE LINE OF reported-zhimsiprescmedicine.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_medicine IN LOCAL MODE
    ENTITY zhimsiprescmedicine
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_medicine
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhimsiprescmedicine.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhimsiprescmedicine.

        ENDIF.
      ENDLOOP.
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

*      LOOP AT entities ASSIGNING FIELD-SYMBOL(<fs_med>).
*
*        IF <fs_med>-Hospitalization = 'NO'
*           AND <fs_med>-FollowDate IS INITIAL.
*
*          APPEND VALUE #(
*            %tky = <fs_med>-%tky
*            %msg = new_message_with_text(
*                     severity = if_abap_behv_message=>severity-error
*                     text     = 'Follow Up Date is Empty '
*                   )
*          ) TO reported-zhimsiprescmedicine.
*
*        ENDIF.
*
*      ENDLOOP.


      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_check.
    READ ENTITIES OF zhims_i_presc_medicine
      IN LOCAL MODE
      ENTITY zhimsiprescmedicine
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_med).

    LOOP AT lt_med ASSIGNING FIELD-SYMBOL(<fs_med>).

      IF <fs_med>-hospitalization = 'NO'
         AND <fs_med>-followdate IS INITIAL.
        APPEND VALUE #(
            %tky = <fs_med>-%tky
                ) TO failed-zhimsiprescmedicine.
        APPEND VALUE #(
          %tky = <fs_med>-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Follow Up Date is Emplty'
                 )
        ) TO reported-zhimsiprescmedicine.

      ENDIF.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
