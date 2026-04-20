*CLASS lhc_zhims_i_zopd_urology_med DEFINITION INHERITING FROM cl_abap_behavior_handler.
*
*  PRIVATE SECTION.
*
*    METHODS mandatory_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_zopd_urology_med~mandatory_check.
*
*ENDCLASS.

*CLASS lhc_zhims_i_zopd_urology_med IMPLEMENTATION.
*
*  METHOD mandatory_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zopd_urology_med.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_zopd_urology_med.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
*    ENTITY zhims_i_zopd_urology_med
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zopd_urology_med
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
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zopd_urology_med.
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
*          APPEND reported_patient  TO reported-zhims_i_zopd_urology_med.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*
*  ENDMETHOD.
*
*ENDCLASS.

CLASS lhc_zhims_i_zopd_urology DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zopd_urology RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zopd_urology RESULT result.
    METHODS fetchopd_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_urology~fetchopd_data.
    METHODS sys_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zopd_urology~sys_datetime.
    METHODS urology_print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zopd_urology~urology_print.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zopd_urology RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_urology~fetchpreviousdata.
*    METHODS mandatory_field_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_zopd_urology~mandatory_field_check.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zopd_urology\_child.

    DATA:
mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhims_i_zopd_urology IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'UROLOGY'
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

    IF requested_authorizations-%action-urology_print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-urology_print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-urology_print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."
  ENDMETHOD.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'UROLOGY'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
    ENTITY zhims_i_zopd_urology
    ALL  FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_urology).

    LOOP AT lt_urology ASSIGNING FIELD-SYMBOL(<fs_urology>).
      APPEND VALUE #( %tky = <fs_urology>-%tky

*       %field-painscore = COND #( WHEN <fs_urology>-painscrn = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*       %field-painmanage = COND #( WHEN <fs_urology>-painscrn = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*       %field-Neckab = COND #( WHEN <fs_urology>-Necktender = 'YES' OR <fs_urology>-Neckthryom = 'YES'
*                               THEN if_abap_behv=>fc-f-mandatory
*                               ELSE if_abap_behv=>fc-f-read_only )

        %field-hosest = COND #( WHEN <fs_urology>-hosreq = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )

        %action-urology_print  = COND #( WHEN <fs_urology>-%is_draft = if_abap_behv=>mk-off AND ls_auth-readflag IS NOT INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )

        %action-edit  = COND #( WHEN ls_auth-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

        %update = COND #(  WHEN ls_auth-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

       %delete = COND #(  WHEN ls_auth-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
                                   ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD fetchopd_data.

    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
    ENTITY zhims_i_zopd_urology ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_nursing).

    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
      ENTITY zhims_i_zopd_urology
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phytemp phyres phypulse phyreh phynote painscore painscrn )
      WITH VALUE #( ( %key         = wa_nurse-%key
                      %is_draft    = wa_nurse-%is_draft
                      patientname  = ls_pat_detl-patientname
                      gender       = ls_pat_detl-gender
                      patientid    = ls_pat_detl-patientid
                      opddate      = ls_pat_detl-opddate
                      doctorname   = ls_pat_detl-doctorname
                      doctorid     = ls_pat_detl-doctorid
                      age          = ls_pat_detl-age
                      ageunit      = ls_pat_detl-age_unit
                      payername    = ls_pat_detl-payername
                      phybp        =  ls_nur_detl-bodypres
                      phytemp      =  ls_nur_detl-bodytemp
                      phyres       =  ls_nur_detl-resprate
                      phypulse     =  ls_nur_detl-pulse
                      phyreh       =  ls_nur_detl-resprate
                      phynote      = ls_nur_detl-emrnote
                      painscore   =  ls_nur_detl-painscore
                      painscrn    =  pain_screen
                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      opddate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
                      doctorid         = if_abap_behv=>mk-on
                      age              = if_abap_behv=>mk-on
                      ageunit         = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
                      phybp           = if_abap_behv=>mk-on
                      phytemp         = if_abap_behv=>mk-on
                      phyres        = if_abap_behv=>mk-on
                      phypulse        = if_abap_behv=>mk-on
                      phyreh       = if_abap_behv=>mk-on
                      phynote       = if_abap_behv=>mk-on
                      painscore    = if_abap_behv=>mk-on
                      painscrn     = if_abap_behv=>mk-on


                       ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD sys_datetime.
    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
    ENTITY zhims_i_zopd_urology ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_urology).

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    MODIFY ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
      ENTITY zhims_i_zopd_urology
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_urology IN it_urology (
                                                %key = ls_urology-%key
                                                %is_draft = ls_urology-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).

  ENDMETHOD.

  METHOD urology_print.

*    TYPES: BEGIN OF ty_chiftxt,
*             chieftxt TYPE zchif_comp1000,
*           END OF ty_chiftxt.
*    TYPES: BEGIN OF ty_chifval,
*             chiefvalue TYPE zchif_comp1000,
*           END OF ty_chifval.
*    TYPES: BEGIN OF ty_pretxt,
*             present_txt TYPE zchif_comp1000,
*           END OF ty_pretxt.
*    TYPES: BEGIN OF ty_preval,
*             present_val TYPE zchif_comp1000,
*           END OF ty_preval.
*    TYPES: BEGIN OF ty_alletxt,
*             allergy_txt TYPE zchif_comp1000,
*           END OF ty_alletxt.
*    TYPES: BEGIN OF ty_alleval,
*             allergy_val TYPE zchif_comp1000,
*           END OF ty_alleval.

    TYPES: BEGIN OF ty_skin_row,
             sky   TYPE zuro_check,   " sky
             skn   TYPE zuro_check,   " skn
             skabf TYPE zabf_500,    " skabf
           END OF ty_skin_row.

    TYPES: BEGIN OF ty_lymph_row,
             lyney TYPE zuro_check,   " lyney
             lynen TYPE zuro_check,   " lynen
             lyaxy TYPE zuro_check,   " lyaxy
             lyaxn TYPE zuro_check,   " lyaxn
             lygry TYPE zuro_check,   " lygry
             lygrn TYPE zuro_check,   " lygrn
             lyabf TYPE zabf_500,   " lyabf
           END OF ty_lymph_row.

    TYPES: BEGIN OF ty_neck_row,
             nmey TYPE zuro_check,   " nmey
             nmen TYPE zuro_check,   " nmen
             nnoy TYPE zuro_check,   " nnoy
             nnon TYPE zuro_check,   " nnon
             nabf TYPE zabf_500,     " nabf
           END OF ty_neck_row.

    TYPES: BEGIN OF ty_resp_row,
             renoy TYPE zuro_check,
             renon TYPE zuro_check,
             recly TYPE zuro_check,
             recln TYPE zuro_check,
             reabf TYPE zabf_500,
           END OF ty_resp_row.

    TYPES:BEGIN OF ty_card_row,
            carry TYPE zuro_check,
            carrn TYPE zuro_check,
            canoy TYPE zuro_check,
            canon TYPE zuro_check,
            caabf TYPE zabf_500,
          END OF ty_card_row.

    TYPES:BEGIN OF ty_neuro_row,
            neapy TYPE zuro_check,
            neapn TYPE zuro_check,
            neoxy TYPE zuro_check,
            neoxn TYPE zuro_check,
            neabf TYPE zabf_500,
          END OF ty_neuro_row.

    TYPES:BEGIN OF ty_genit_row,
            geany  TYPE zuro_check,
            geann  TYPE zuro_check,
            geray  TYPE zuro_check,
            geepy  TYPE zuro_check,
            geran  TYPE zuro_check,
            geepn  TYPE zuro_check,
            getesy TYPE zuro_check,
            getesn TYPE zuro_check,
            geury  TYPE zuro_check,
            geurn  TYPE zuro_check,
            gepeny TYPE zuro_check,
            gepenn TYPE zuro_check,
            gepry  TYPE zuro_check,
            geprn  TYPE zuro_check,
            gereny TYPE zuro_check,
            gerenn TYPE zuro_check,
            gerecy TYPE zuro_check,
            gerecn TYPE zuro_check,
            geabf  TYPE zabf_500,
          END OF ty_genit_row.

    TYPES: BEGIN OF ty_gastro_row,
             gaby   TYPE zuro_check,
             gabn   TYPE zuro_check,
             ghey   TYPE zuro_check,
             ghen   TYPE zuro_check,
             gany   TYPE zuro_check,
             gann   TYPE zuro_check,
             gguy   TYPE zuro_check,
             ggun   TYPE zuro_check,
             gasoth TYPE zchiefcomp,
             gasabf TYPE zabf_500,
           END OF ty_gastro_row.


*    TYPES: BEGIN OF ty_row1_field,
*             sky   TYPE zuro_check,
*             skn   TYPE zuro_check,
*             skabf TYPE zabf_500,
*             lyney TYPE zuro_check,
*             lyaxy TYPE zuro_check,
*             lygry TYPE zuro_check,
*             lynen TYPE zuro_check,
*             lyaxn TYPE zuro_check,
*             lygrn TYPE zuro_check,
*             lyabf TYPE zabf_500,
*           END OF ty_row1_field.
*
*    TYPES: BEGIN OF ty_row2_field,
*             nmey  TYPE zuro_check,
*             nnoy  TYPE zuro_check,
*             nmen  TYPE zuro_check,
*             nnon  TYPE zuro_check,
*             nabf  TYPE zabf_500,
*             renoy TYPE zuro_check,
*             recly TYPE zuro_check,
*             renon TYPE zuro_check,
*             recln TYPE zuro_check,
*             reabf TYPE zabf_500,
*           END OF ty_row2_field.
*
*    TYPES: BEGIN OF ty_row3_field,
*             carry TYPE zuro_check,
*             canoy TYPE zuro_check,
*             carrn TYPE zuro_check,
*             canon TYPE zuro_check,
*             caabf TYPE zabf_500,
*             neapy TYPE zuro_check,
*             neoxy TYPE zuro_check,
*             neapn TYPE zuro_check,
*             neoxn TYPE zuro_check,
*             neabf TYPE zabf_500,
*           END OF ty_row3_field.
*
*    TYPES: BEGIN OF ty_row4_field,
*             geany  TYPE zuro_check,
*             geann  TYPE zuro_check,
*             geray  TYPE zuro_check,
*             geepy  TYPE zuro_check,
*             geran  TYPE zuro_check,
*             geepn  TYPE zuro_check,
*             getesy TYPE zuro_check,
*             getesn TYPE zuro_check,
*             geury  TYPE zuro_check,
*             geurn  TYPE zuro_check,
*             gepeny TYPE zuro_check,
*             gepenn TYPE zuro_check,
*             gepry  TYPE zuro_check,
*             geprn  TYPE zuro_check,
*             gereny TYPE zuro_check,
*             gerenn TYPE zuro_check,
*             gerecy TYPE zuro_check,
*             gerecn TYPE zuro_check,
*             geabf  TYPE zabf_500,
*             gaby   TYPE zuro_check,
*             gabn   TYPE zuro_check,
*             ghey   TYPE zuro_check,
*             ghen   TYPE zuro_check,
*             gany   TYPE zuro_check,
*             gann   TYPE zuro_check,
*             gguy   TYPE zuro_check,
*             ggun   TYPE zuro_check,
*             gasoth TYPE zchiefcomp,
*             gasabf TYPE zabf_500,
*           END OF ty_row4_field.

    TYPES: BEGIN OF ty_medicine,
             medi     TYPE zmoleculedes,
             route    TYPE zroute,
             dosage   TYPE zdose,
             value    TYPE n LENGTH 3,
             duration TYPE zmeddurn,
             when     TYPE zwhen,
           END OF ty_medicine.

    TYPES: BEGIN OF ty_med_others,
             medi_other TYPE zmoleculedes,
             others     TYPE c LENGTH 40,
           END OF ty_med_others.

    DATA :
*           it_chiftxt  TYPE STANDARD TABLE OF ty_chiftxt,
*           wa_chiftxt  TYPE ty_chiftxt,
*           it_chifval  TYPE STANDARD TABLE OF ty_chifval,
*           wa_chifval  TYPE ty_chifval,
*           it_pretxt   TYPE STANDARD TABLE OF ty_pretxt,
*           wa_pretxt   TYPE ty_pretxt,
*           it_preval   TYPE STANDARD TABLE OF ty_preval,
*           wa_preval   TYPE ty_preval,
*           it_alletxt  TYPE STANDARD TABLE OF ty_alletxt,
*           wa_alletxt  TYPE ty_alletxt,
*           it_alleval  TYPE STANDARD TABLE OF ty_alleval,
*           wa_alleval  TYPE ty_alleval,
      it_row1     TYPE STANDARD TABLE OF ty_skin_row,
      wa_row1     TYPE ty_skin_row,
      it_row2     TYPE STANDARD TABLE OF ty_lymph_row,
      wa_row2     TYPE ty_lymph_row,
      it_row3     TYPE STANDARD TABLE OF ty_neck_row,
      wa_row3     TYPE ty_neck_row,
      it_row4     TYPE STANDARD TABLE OF ty_resp_row,
      wa_row4     TYPE ty_resp_row,
      it_row5     TYPE STANDARD TABLE OF ty_card_row,
      wa_row5     TYPE ty_card_row,
      it_row6     TYPE STANDARD TABLE OF ty_neuro_row,
      wa_row6     TYPE ty_neuro_row,
      it_row7     TYPE STANDARD TABLE OF ty_genit_row,
      wa_row7     TYPE ty_genit_row,
      it_row8     TYPE STANDARD TABLE OF ty_gastro_row,
      wa_row8     TYPE ty_gastro_row,
      it_medicine TYPE STANDARD TABLE OF ty_medicine,
      wa_medicine TYPE ty_medicine,
      it_medoth   TYPE STANDARD TABLE OF ty_med_others,
      wa_medoth   TYPE ty_med_others.

    TYPES: BEGIN OF ty_urology,
             opd_bill       TYPE zadm_id,
             patname        TYPE zpatient_name,
             doc_name       TYPE zdoctorname,
             bill_date      TYPE zdate,
             pat_age        TYPE c LENGTH 50,
             uhid           TYPE zadm_id,
             gender         TYPE zgender,
             vist_date      TYPE zdate,
             payername      TYPE c LENGTH 120,
             chieftxt       TYPE zchif_comp1000,
             chiefvalue     TYPE zchif_comp1000,
             present_txt    TYPE zchif_comp1000,
             present_val    TYPE zchif_comp1000,
             allergy_txt    TYPE zchif_comp1000,
             allergy_val    TYPE zchif_comp1000,
             nopain         TYPE  c LENGTH 1,
             pain           TYPE c LENGTH 1,
             pain_score     TYPE zpainscore,
             pmd_no         TYPE c LENGTH 1,
             pmd_yes        TYPE c LENGTH 1,
             past_medi      TYPE zchif_comp1000,
             family_hist    TYPE zchif_comp1000,
             social_hist    TYPE zchif_comp1000,
             current_medi   TYPE zchif_comp1000,
             bp             TYPE zvital_sg,
             temp           TYPE zvital_sg,
             resp           TYPE zvital_sg,
             height         TYPE zvital_sg,
             weight         TYPE zvital_sg,
             pulse          TYPE zvital_sg,
             rhythm         TYPE zvital_sg,
             char           TYPE zvital_sg,
             phynote        TYPE c LENGTH 50,
             genapp         TYPE zchif_comp1000,
             devlop_his     TYPE string,
             progonosis     TYPE string,
             nutri_good     TYPE string,
             pdfd           TYPE zchif_comp1000,
             inv_plan       TYPE zchif_comp1000,
             medi_adv       TYPE zchif_comp1000,
             hr_yes         TYPE c LENGTH 1,
             hr_no          TYPE c LENGTH 1,
             elos           TYPE zchif_comp1000,
             remarks_val    TYPE zchif_comp1000,
             follow_dt      TYPE zdate,
             doc_name2      TYPE zchiefcomp,
             doc_deg        TYPE zchiefcomp,
             signature      TYPE zattach,
             doc_reg_no     TYPE c LENGTH 60,
             curr_date      TYPE datum,
             curr_time      TYPE uzeit,
             skin_item      TYPE STANDARD TABLE OF ty_skin_row WITH NON-UNIQUE DEFAULT KEY,
             lymph_item     TYPE STANDARD TABLE OF ty_lymph_row WITH NON-UNIQUE DEFAULT KEY,
             neck_item      TYPE STANDARD TABLE OF ty_neck_row WITH NON-UNIQUE DEFAULT KEY,
             resp_item      TYPE STANDARD TABLE OF ty_resp_row WITH NON-UNIQUE DEFAULT KEY,
             card_item      TYPE STANDARD TABLE OF ty_card_row WITH NON-UNIQUE DEFAULT KEY,
             neuro_item     TYPE STANDARD TABLE OF ty_neuro_row WITH NON-UNIQUE DEFAULT KEY,
             genit_item     TYPE STANDARD TABLE OF ty_genit_row WITH NON-UNIQUE DEFAULT KEY,
             gastro_item    TYPE STANDARD TABLE OF ty_gastro_row WITH NON-UNIQUE DEFAULT KEY,
*             row1_field     TYPE STANDARD TABLE OF ty_row1_field WITH NON-UNIQUE DEFAULT KEY,
*             ROW2_FIELd     TYPE STANDARD TABLE OF ty_row2_field WITH NON-UNIQUE DEFAULT KEY,
*             row3_field     TYPE STANDARD TABLE OF ty_row3_field WITH NON-UNIQUE DEFAULT KEY,
*             row4_field     TYPE STANDARD TABLE OF ty_row4_field WITH NON-UNIQUE DEFAULT KEY,
             discharge_item TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             row_other      TYPE STANDARD TABLE OF ty_med_others WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_urology.

    DATA : it_xml TYPE STANDARD TABLE OF ty_urology,
           wa_xml TYPE ty_urology.


    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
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
    DATA: rs_template TYPE ty_template_body.


    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.
    DATA: lv_cdate TYPE datum .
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


    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
    ENTITY zhims_i_zopd_urology ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_urolory).

    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
    ENTITY zhims_i_zopd_urology BY \_child ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_urolory_med).

    LOOP AT it_urolory ASSIGNING FIELD-SYMBOL(<fs_opd_urology_pdf>).

      SELECT SINGLE * FROM zhims_i_zopd_nursing_station
      WHERE opdbill = @<fs_opd_urology_pdf>-opdbill
      INTO @DATA(ls_nurs_detl).

      SELECT SINGLE * FROM zopd_bill
      WHERE opd_bill = @<fs_opd_urology_pdf>-opdbill
      INTO @DATA(ls_payer).

      SELECT SINGLE * FROM zclinic_book
      WHERE opd_id = @<fs_opd_urology_pdf>-opdbill
      AND doctorid = @<fs_opd_urology_pdf>-doctorid
      INTO @DATA(ls_clinic).

      SELECT SINGLE zage , zage_unit, zgender FROM zhims_i_patient_reg
      WHERE customerid EQ @<fs_opd_urology_pdf>-patientid
      INTO ( @DATA(lv_age), @DATA(lv_ageunit), @DATA(lv_gender)  ).

      SELECT SINGLE zdob FROM zhims_i_patient_reg
      WHERE customerid EQ @<fs_opd_urology_pdf>-patientid
      INTO @DATA(lv_dob).

      DATA fullname TYPE c LENGTH 82.
      SELECT SINGLE * FROM zpatient_reg
      WHERE  customerid = @<fs_opd_urology_pdf>-patientid
      INTO @DATA(ls_name1).

      CONCATENATE ls_name1-zfname ls_name1-zmname ls_name1-zlname INTO fullname SEPARATED BY space.


      DATA(obj_class) = NEW zdate_to_age(  ).

      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      SHIFT lv_age LEFT DELETING LEADING '0'.
      IF lv_dob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE lv_age lv_ageunit INTO wa_xml-pat_age SEPARATED BY space.
      ENDIF.

      wa_xml-payername         = ls_payer-payername.
      wa_xml-opd_bill          = <fs_opd_urology_pdf>-opdbill.
*      wa_xml-patname           = ls_payer-pat_name.
      wa_xml-patname           = fullname.
      wa_xml-doc_name          = ls_clinic-docname.
      wa_xml-bill_date         = ls_payer-zdate.
      wa_xml-uhid              = <fs_opd_urology_pdf>-patientid.
      wa_xml-gender            = lv_gender.
      wa_xml-vist_date         = ls_clinic-book_date.

*      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_opd_urology_pdf>-Zcreatedby INTO @wa_xml-signature.

      DATA docid TYPE zdoc_visit_id.
      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_opd_urology_pdf>-zcreatedby INTO @DATA(doc_detils).
      docid = doc_detils-doctorid.
      DATA(lv_doc_id) = |{ docid ALPHA = IN }|.
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doc_id
      INTO @DATA(ls_doctor).
      wa_xml-doc_deg    = ls_doctor-doctordegree.
      wa_xml-doc_reg_no = ls_doctor-doctorreg.
      wa_xml-doc_name2  = ls_doctor-doctorname.

      wa_xml-signature  = doc_detils-attachment.

      IF <fs_opd_urology_pdf>-chiefcomp IS NOT INITIAL.
        wa_xml-chieftxt = 'Chief Complaint:'.
        wa_xml-chiefvalue  = <fs_opd_urology_pdf>-chiefcomp.
      ENDIF.
      IF <fs_opd_urology_pdf>-histprill IS NOT INITIAL.
        wa_xml-present_txt = 'History of Present Illness:'.
        wa_xml-present_val  = <fs_opd_urology_pdf>-histprill.
      ENDIF.
      IF <fs_opd_urology_pdf>-allergy IS NOT INITIAL.
        wa_xml-allergy_txt = 'Allergy Profile:'.
        wa_xml-allergy_val  = <fs_opd_urology_pdf>-allergy.
      ENDIF.

      IF <fs_opd_urology_pdf>-painscrn = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.

        wa_xml-pain_score    = <fs_opd_urology_pdf>-painscore.
        IF <fs_opd_urology_pdf>-painmanage = 'YES'.
          wa_xml-pmd_no      = '0'.
          wa_xml-pmd_yes      = '1'.
        ELSEIF  <fs_opd_urology_pdf>-painmanage = 'NO'.
          wa_xml-pmd_no      = '1'.
          wa_xml-pmd_yes      = '0'.
        ENDIF.
      ELSEIF <fs_opd_urology_pdf>-painscrn = 'NO'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ENDIF.

      wa_xml-past_medi     = <fs_opd_urology_pdf>-pamedhist.
      wa_xml-family_hist   = <fs_opd_urology_pdf>-famiyhist.
      wa_xml-social_hist   = <fs_opd_urology_pdf>-socialhist.

      wa_xml-current_medi  = <fs_opd_urology_pdf>-currmed.

      wa_xml-pulse         = <fs_opd_urology_pdf>-phypulse .
      wa_xml-bp            = <fs_opd_urology_pdf>-phybp.
      wa_xml-resp          = <fs_opd_urology_pdf>-phyres.
      wa_xml-rhythm        = <fs_opd_urology_pdf>-phyreh.
*      wa_xml-height        = <fs_opd_urology_pdf>-phy_height.
*      wa_xml-weight        = <fs_opd_urology_pdf>-phy_weight.
      wa_xml-temp          = <fs_opd_urology_pdf>-phytemp.
      wa_xml-genapp          = <fs_opd_urology_pdf>-genappear.
      wa_xml-phynote       = <fs_opd_urology_pdf>-phynote.

      wa_xml-devlop_his = <fs_opd_urology_pdf>-develophis.
      wa_xml-nutri_good = <fs_opd_urology_pdf>-nutition.
      wa_xml-progonosis = <fs_opd_urology_pdf>-prognosis.

      IF <fs_opd_urology_pdf>-skinras = 'YES'.                   """SKIN"""
        wa_row1-sky = <fs_opd_urology_pdf>-skinras.
      ELSE.
        wa_row1-skn = <fs_opd_urology_pdf>-skinras.
      ENDIF.
      wa_row1-skabf = <fs_opd_urology_pdf>-skinab.

      APPEND wa_row1 TO it_row1.

      IF <fs_opd_urology_pdf>-lymneck = 'YES'.                """"LYMPHADENOPATHY"""
        wa_row2-lyney = <fs_opd_urology_pdf>-lymneck.
      ELSE.
        wa_row2-lynen = <fs_opd_urology_pdf>-lymneck.
      ENDIF.
      IF <fs_opd_urology_pdf>-lymaxill = 'YES'.                """"LYMPHADENOPATHY"""
        wa_row2-lyaxy = <fs_opd_urology_pdf>-lymaxill.
      ELSE.
        wa_row2-lyaxn = <fs_opd_urology_pdf>-lymaxill.
      ENDIF.
      IF <fs_opd_urology_pdf>-lymgroin = 'YES'.                """"LYMPHADENOPATHY"""
        wa_row2-lygry = <fs_opd_urology_pdf>-lymgroin.
      ELSE.
        wa_row2-lygrn = <fs_opd_urology_pdf>-lymgroin.
      ENDIF.
      wa_row2-lyabf = <fs_opd_urology_pdf>-lymab.

      APPEND wa_row2 TO wa_xml-lymph_item.

      IF <fs_opd_urology_pdf>-necktender = 'YES'.                     """NECK"""
        wa_row3-nmey = <fs_opd_urology_pdf>-necktender.
      ELSE.
        wa_row3-nmen = <fs_opd_urology_pdf>-necktender.
      ENDIF.
      IF <fs_opd_urology_pdf>-neckthryom = 'YES'.                     """NECK"""
        wa_row3-nnoy = <fs_opd_urology_pdf>-neckthryom.
      ELSE.
        wa_row3-nnon = <fs_opd_urology_pdf>-neckthryom.
      ENDIF.
      wa_row3-nabf = <fs_opd_urology_pdf>-neckab.

      APPEND wa_row3 TO wa_xml-neck_item.

      IF <fs_opd_urology_pdf>-respnorm = 'YES'.                   """RESPIRATORY"""
        wa_row4-renoy = <fs_opd_urology_pdf>-respnorm.
      ELSE.
        wa_row4-renon = <fs_opd_urology_pdf>-respnorm.
      ENDIF.
      IF <fs_opd_urology_pdf>-respclear = 'YES'.                   """RESPIRATORY"""
        wa_row4-recly = <fs_opd_urology_pdf>-respclear.
      ELSE.
        wa_row4-recln = <fs_opd_urology_pdf>-respclear.
      ENDIF.
      wa_row4-reabf = <fs_opd_urology_pdf>-respab.

      APPEND wa_row4 TO wa_xml-resp_item.

      IF <fs_opd_urology_pdf>-cardrr = 'YES'.                    """CARDIOVASCULAR"""
        wa_row5-carry = <fs_opd_urology_pdf>-cardrr.
      ELSE.
        wa_row5-carrn = <fs_opd_urology_pdf>-cardrr.
      ENDIF.
      IF <fs_opd_urology_pdf>-cardperi = 'YES'.                  """CARDIOVASCULAR"""
        wa_row5-canoy = <fs_opd_urology_pdf>-cardperi.
      ELSE.
        wa_row5-canon = <fs_opd_urology_pdf>-cardperi.
      ENDIF.
      wa_row5-caabf = <fs_opd_urology_pdf>-cardab.

      APPEND wa_row5 TO wa_xml-card_item.

      IF <fs_opd_urology_pdf>-neuroapp = 'YES'.                    """NEURO/PSYCHIATRIC"""
        wa_row6-neapy = <fs_opd_urology_pdf>-neuroapp.
      ELSE.
        wa_row6-neapn = <fs_opd_urology_pdf>-neuroapp.
      ENDIF.
      IF <fs_opd_urology_pdf>-neuroox3 = 'YES'.                    """NEURO/PSYCHIATRIC"""
        wa_row6-neoxy = <fs_opd_urology_pdf>-neuroox3.
      ELSE.
        wa_row6-neoxn = <fs_opd_urology_pdf>-neuroox3.
      ENDIF.
      wa_row6-neabf = <fs_opd_urology_pdf>-neuroab.

      APPEND wa_row6 TO wa_xml-neuro_item.

      IF <fs_opd_urology_pdf>-genanus = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-geany = <fs_opd_urology_pdf>-genanus.
      ELSE.
        wa_row7-geann = <fs_opd_urology_pdf>-genanus.
      ENDIF.
      IF <fs_opd_urology_pdf>-genrashs = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-geray = <fs_opd_urology_pdf>-genrashs.
      ELSE.
        wa_row7-geran = <fs_opd_urology_pdf>-genrashs.
      ENDIF.
      IF <fs_opd_urology_pdf>-genepid = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-geepy = <fs_opd_urology_pdf>-genepid.
      ELSE.
        wa_row7-geepn = <fs_opd_urology_pdf>-genepid.
      ENDIF.
      IF <fs_opd_urology_pdf>-gentest = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-getesy = <fs_opd_urology_pdf>-gentest.
      ELSE.
        wa_row7-getesn = <fs_opd_urology_pdf>-gentest.
      ENDIF.
      IF <fs_opd_urology_pdf>-genureth = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-geury = <fs_opd_urology_pdf>-genureth.
      ELSE.
        wa_row7-geurn = <fs_opd_urology_pdf>-genureth.
      ENDIF.
      IF <fs_opd_urology_pdf>-genpenli = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-gepeny = <fs_opd_urology_pdf>-genpenli.
      ELSE.
        wa_row7-gepenn = <fs_opd_urology_pdf>-genpenli.
      ENDIF.
      IF <fs_opd_urology_pdf>-genprost = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-gepry = <fs_opd_urology_pdf>-genprost.
      ELSE.
        wa_row7-geprn = <fs_opd_urology_pdf>-genprost.
      ENDIF.
      IF <fs_opd_urology_pdf>-genrenal = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-gereny = <fs_opd_urology_pdf>-genrenal.
      ELSE.
        wa_row7-gerenn = <fs_opd_urology_pdf>-genrenal.
      ENDIF.
      IF <fs_opd_urology_pdf>-genrect = 'YES'.                    """GENITOURINARY (MALE)"""
        wa_row7-gerecy = <fs_opd_urology_pdf>-genrect.
      ELSE.
        wa_row7-gerecn = <fs_opd_urology_pdf>-genrect.
      ENDIF.
      wa_row7-geabf = <fs_opd_urology_pdf>-genab.

      APPEND wa_row7 TO wa_xml-genit_item.

      IF <fs_opd_urology_pdf>-gasabdo = 'YES'.                    """GASTROINTESTINAL"""
        wa_row8-gaby = <fs_opd_urology_pdf>-gasabdo.
      ELSE.
        wa_row8-gabn = <fs_opd_urology_pdf>-gasabdo.
      ENDIF.
      IF <fs_opd_urology_pdf>-gashepat = 'YES'.                    """GASTROINTESTINAL"""
        wa_row8-ghey = <fs_opd_urology_pdf>-gashepat.
      ELSE.
        wa_row8-ghen = <fs_opd_urology_pdf>-gashepat.
      ENDIF.
      IF <fs_opd_urology_pdf>-gashern = 'YES'.                    """GASTROINTESTINAL"""
        wa_row8-gany = <fs_opd_urology_pdf>-gashern.
      ELSE.
        wa_row8-gann = <fs_opd_urology_pdf>-gashern.
      ENDIF.
      IF <fs_opd_urology_pdf>-gasguia = 'YES'.                    """GASTROINTESTINAL"""
        wa_row8-gguy = <fs_opd_urology_pdf>-gasguia.
      ELSE.
        wa_row8-ggun = <fs_opd_urology_pdf>-gasguia.
      ENDIF.
      wa_row8-gasabf = <fs_opd_urology_pdf>-gasab.
      wa_row8-gasoth = <fs_opd_urology_pdf>-othcomm.

      APPEND wa_row8 TO wa_xml-gastro_item.

      SORT : it_urolory_med BY slno ASCENDING.
*      DATA(note_flag) = 1.
      LOOP AT it_urolory_med ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
        wa_medicine-medi  =       <fs_med_pdf>-molecule.
        wa_medicine-route  =       <fs_med_pdf>-route .
        wa_medicine-dosage =      <fs_med_pdf>-dosage.
        wa_medicine-value  =       <fs_med_pdf>-value .
        wa_medicine-duration   =       <fs_med_pdf>-duration .
        wa_medicine-when   =       <fs_med_pdf>-zwhen .
        IF <fs_med_pdf>-note IS NOT INITIAL.
          wa_medoth-medi_other = <fs_med_pdf>-molecule.
          wa_medoth-others = <fs_med_pdf>-note.

          APPEND wa_medoth TO it_medoth.
          CLEAR: wa_medoth.
        ENDIF.

        APPEND wa_medicine TO it_medicine.
        CLEAR: wa_medicine.
      ENDLOOP.


*      APPEND wa_chiftxt TO it_chiftxt.
*      CLEAR: wa_chiftxt.
*      APPEND wa_chifval TO it_chifval.
*      CLEAR: wa_chifval.
*      APPEND wa_pretxt TO it_pretxt.
*      CLEAR: wa_pretxt.
*      APPEND wa_preval TO it_preval.
*      CLEAR: wa_preval.
*      APPEND wa_alletxt TO it_alletxt.
*      CLEAR: wa_alletxt.
*      APPEND wa_alleval TO it_alleval.
*      CLEAR: wa_alleval.

*      APPEND wa_row1 TO it_row1.
*      CLEAR: wa_row1.
*      APPEND wa_row2 TO it_row2.
*      CLEAR: wa_row2.
*      APPEND wa_row3 TO it_row3.
*      CLEAR: wa_row3.
*      APPEND wa_row4 TO it_row4.
*      CLEAR: wa_row4.


      wa_xml-pdfd          = <fs_opd_urology_pdf>-provdia.
      wa_xml-inv_plan      = <fs_opd_urology_pdf>-invstpl.
      wa_xml-medi_adv      = <fs_opd_urology_pdf>-maintreat.
      IF <fs_opd_urology_pdf>-hosreq = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = <fs_opd_urology_pdf>-hosest.
      ELSEIF <fs_opd_urology_pdf>-hosreq = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-remarks_val = <fs_opd_urology_pdf>-remarks.
      wa_xml-follow_dt = <fs_opd_urology_pdf>-followdt.
      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.

*      MOVE-CORRESPONDING it_chiftxt TO wa_xml-row1.
*      MOVE-CORRESPONDING it_chifval TO wa_xml-row2.
*      MOVE-CORRESPONDING it_pretxt TO wa_xml-row3.
*      MOVE-CORRESPONDING it_preval TO wa_xml-row4.
*      MOVE-CORRESPONDING it_alletxt TO wa_xml-row5.
*      MOVE-CORRESPONDING it_alleval TO wa_xml-row6.
      MOVE-CORRESPONDING it_row1 TO wa_xml-skin_item.
*      MOVE-CORRESPONDING it_row2 TO wa_xml-row2_field.
*      MOVE-CORRESPONDING it_row3 TO wa_xml-row3_field.
*      MOVE-CORRESPONDING it_row4 TO wa_xml-row4_field.
      MOVE-CORRESPONDING it_medicine TO wa_xml-discharge_item.
      MOVE-CORRESPONDING it_medoth TO wa_xml-row_other.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_urology_trans SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

      " Prepare form name based on location
      DATA(lv_form_name) = COND string( WHEN ls_name1-zloc_detl = 'KOLKATA'
                                         THEN 'ZOPD_PRES_UROLOGY_V2'
                                        WHEN ls_name1-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_UROLOGY' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRES_UROLOGY_V2' ).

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
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRES_UROLOGY_V2/templates/ZOPD_PRES_UROLOGY_V2' ).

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

      <fs_opd_urology_pdf>-attachment = lv_pdf.
      <fs_opd_urology_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_opd_urology_pdf>-opdbill '.PDF' INTO <fs_opd_urology_pdf>-filename.

      MODIFY ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
      ENTITY zhims_i_zopd_urology
      UPDATE FIELDS ( attachment mimetype filename )
      WITH CORRESPONDING #( it_urolory )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

    ENDLOOP.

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

  METHOD earlynumbering_cba_child.

    SELECT opdbill, slno, zuuid FROM zurology_meddt
      FOR ALL ENTRIES IN @entities
      WHERE opdbill = @entities-opdbill
      AND zuuid = @entities-zuuid
       INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_s TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zopd_urology_med
       WHERE opdbill = @ls_final_key-opdbill
       AND zuuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        " Data added
        IF lt_tab IS NOT INITIAL.
          ls_item-slno = lv_itemno.
        ELSE.
          lv_s = lv_s + 1.
          ls_item-slno = lv_s.
        ENDIF.
        "Data added

        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuuid = ls_final_key-zuuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_urology_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.



*******************************************Added by Kailash Yogik on 08.11.25******************************************************************
  METHOD fetchpreviousdata.

    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
     ENTITY zhims_i_zopd_urology
     ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zopd_urology
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
        ENTITY zhims_i_zopd_urology BY \_child
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zopd_urology_med
        WHERE opdbill = @ls_card-opdbill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
           ENTITY zhims_i_zopd_urology
           UPDATE FIELDS ( chiefcomp  histprill allergy painscrn painscore painmanage pamedhist famiyhist socialhist currmed
            phybp phytemp phyres phypulse phyreh phychar genappear necktender neckthryom neckab cardrr cardperi cardab
            skinras skinab lymneck lymaxill lymgroin lymab respnorm respclear respab neuroapp neuroox3 neuroab genanus genrashs
              genepid gentest genureth genpenli genprost genrenal genrect genab gasabdo gashepat gashern gasguia gasab othcomm
              provdia invstpl maintreat hosreq hosest remarks followdt )



           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           chiefcomp  = ls_card-chiefcomp
                           histprill  = ls_card-histprill
                           allergy    = ls_card-allergy
                           painscrn = ls_card-painscrn
                           painscore = ls_card-painscore
                           painmanage  = ls_card-painmanage
                           pamedhist  = ls_card-pamedhist
                           famiyhist  = ls_card-famiyhist
                           socialhist = ls_card-socialhist
                           currmed   = ls_card-currmed
                           phybp    = ls_card-phybp
                           phytemp   = ls_card-phytemp
                           phyres   = ls_card-phyres
                           phypulse = ls_card-phypulse
                           phyreh    = ls_card-phyreh
                           phychar   = ls_card-phychar
                           genappear   = ls_card-genappear
                           necktender   = ls_card-necktender
                           neckthryom   = ls_card-neckthryom
                           neckab     = ls_card-neckab
                           cardrr     = ls_card-cardrr
                           cardperi   = ls_card-cardperi
                           cardab     = ls_card-cardab
                           skinras    = ls_card-skinras
                           skinab     = ls_card-skinab
                           lymneck     = ls_card-lymneck
                           lymaxill    = ls_card-lymaxill
                           lymgroin    = ls_card-lymgroin
                           lymab       = ls_card-lymab
                           respnorm    = ls_card-respnorm
                           respclear   = ls_card-respclear
                           respab      = ls_card-respab
                           neuroapp    = ls_card-neuroapp
                           neuroox3    = ls_card-neuroox3
                           neuroab     = ls_card-neuroab
                           genanus     = ls_card-genanus
                           genrashs    = ls_card-genrashs
                           genepid     = ls_card-genepid
                           gentest    = ls_card-gentest
                           genureth    = ls_card-genureth
                           genpenli     = ls_card-genpenli
                           genprost     = ls_card-genprost
                           genrenal  = ls_card-genrenal
                           genrect   = ls_card-genrect
                           genab      = ls_card-genab
                           gasabdo    = ls_card-gasabdo
                           gashepat   = ls_card-gashepat
                           gashern    = ls_card-gashern
                           gasguia    = ls_card-gasguia
                           gasab     = ls_card-gasab
                           othcomm   = ls_card-othcomm
                           provdia   = ls_card-provdia
                           invstpl    = ls_card-invstpl
                           maintreat   = ls_card-maintreat
                           hosreq      = ls_card-hosreq
                           hosest      = ls_card-hosest
                           remarks    = ls_card-remarks
                           followdt    = ls_card-followdt


                       %control  = VALUE #(
                          chiefcomp    = if_abap_behv=>mk-on
                           histprill    = if_abap_behv=>mk-on
                           allergy    = if_abap_behv=>mk-on
                           painscrn    = if_abap_behv=>mk-on
                           painscore    = if_abap_behv=>mk-on
                           painmanage    = if_abap_behv=>mk-on
                           pamedhist    = if_abap_behv=>mk-on
                           famiyhist    = if_abap_behv=>mk-on
                           socialhist    = if_abap_behv=>mk-on
                           currmed   = if_abap_behv=>mk-on
                           phybp    = if_abap_behv=>mk-on
                           phytemp    = if_abap_behv=>mk-on
                           phyres    = if_abap_behv=>mk-on
                           phypulse    = if_abap_behv=>mk-on
                           phyreh    = if_abap_behv=>mk-on
                           phychar    = if_abap_behv=>mk-on
                           genappear    = if_abap_behv=>mk-on
                           necktender    = if_abap_behv=>mk-on
                           neckthryom    = if_abap_behv=>mk-on
                           neckab    = if_abap_behv=>mk-on
                           cardrr    = if_abap_behv=>mk-on
                           cardperi    = if_abap_behv=>mk-on
                           cardab   = if_abap_behv=>mk-on
                           skinras    = if_abap_behv=>mk-on
                           skinab    = if_abap_behv=>mk-on
                           lymneck   = if_abap_behv=>mk-on
                           lymaxill    = if_abap_behv=>mk-on
                           lymgroin   = if_abap_behv=>mk-on
                           lymab    = if_abap_behv=>mk-on
                           respnorm    = if_abap_behv=>mk-on
                           respclear    = if_abap_behv=>mk-on
                           respab   = if_abap_behv=>mk-on
                           neuroapp    = if_abap_behv=>mk-on
                           neuroox3    = if_abap_behv=>mk-on
                           neuroab    = if_abap_behv=>mk-on
                           genanus    = if_abap_behv=>mk-on
                           genrashs   = if_abap_behv=>mk-on
                           genepid    = if_abap_behv=>mk-on
                           gentest    = if_abap_behv=>mk-on
                           genureth    = if_abap_behv=>mk-on
                           genpenli    = if_abap_behv=>mk-on
                           genprost    = if_abap_behv=>mk-on
                           genrenal    = if_abap_behv=>mk-on
                           genrect    = if_abap_behv=>mk-on
                           genab    = if_abap_behv=>mk-on
                           gasabdo    = if_abap_behv=>mk-on
                           gashepat    = if_abap_behv=>mk-on
                           gashern    = if_abap_behv=>mk-on
                           gasguia    = if_abap_behv=>mk-on
                           gasab    = if_abap_behv=>mk-on
                           othcomm   = if_abap_behv=>mk-on
                           provdia    = if_abap_behv=>mk-on
                           invstpl    = if_abap_behv=>mk-on
                           maintreat    = if_abap_behv=>mk-on
                           hosreq    = if_abap_behv=>mk-on
                           hosest   = if_abap_behv=>mk-on
                           remarks    = if_abap_behv=>mk-on
                           followdt   = if_abap_behv=>mk-on

                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opdbill.

          ls_child-%is_draft  = '01'.
          ls_child-zuuid      = wa_data-zuuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-molecule = ls_item-molecule.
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

        MODIFY ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
          ENTITY zhims_i_zopd_urology
            CREATE BY \_child
              AUTO FILL CID
              FIELDS ( medcinname  molecule route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_data-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        medcinname = ls_c-medcinname
                        molecule    = ls_c-molecule
                        route      = ls_c-route
                        dosage     = ls_c-dosage
                        value      = ls_c-value
                        duration   = ls_c-duration
                        zwhen      = ls_c-zwhen
                        note       = ls_c-note
                        %control = VALUE #(
                          medcinname = if_abap_behv=>mk-on
                          molecule =   if_abap_behv=>mk-on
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
**************************************************Ended by Kailash Yogik***********************************************************
*  METHOD mandatory_field_check.
*
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zopd_urology.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_zopd_urology.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_zopd_urology IN LOCAL MODE
*    ENTITY zhims_i_zopd_urology
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zopd_urology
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
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid    ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zopd_urology.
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
*          APPEND reported_patient  TO reported-zhims_i_zopd_urology.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*
*  ENDMETHOD.

ENDCLASS.
