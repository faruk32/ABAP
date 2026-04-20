CLASS lhc_zhims_i_presc_antenal_m DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_presc_antenal_m~mandatory_check.

ENDCLASS.

CLASS lhc_zhims_i_presc_antenal_m IMPLEMENTATION.

  METHOD mandatory_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_antenal_m.
    DATA reported_patient LIKE LINE OF reported-zhims_i_presc_antenal_m.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
    ENTITY zhims_i_presc_antenal_m
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_antenal_m
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_presc_antenal_m.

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

          APPEND reported_patient  TO reported-zhims_i_presc_antenal_m.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


CLASS lhc_zhimsiprescantenal DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhimsiprescantenal RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhimsiprescantenal RESULT result.

*    METHODS Print FOR MODIFY
*      IMPORTING keys FOR ACTION ZhimsIPrescAntenal~Print.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescantenal~print RESULT result.
    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.
    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescantenal~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescantenal~system_datetime.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhimsiprescantenal RESULT result.

    METHODS fetchdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescantenal~fetchdata.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhimsiprescantenal~mandatory_field_check.
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""  MK ENSETU
    METHODS earlynumbering_cba_antenal FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescantenal\_antenal.
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""
    METHODS earlynumbering_cba_anitem FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescantenal\_anitem.





ENDCLASS.

CLASS lhc_zhimsiprescantenal IMPLEMENTATION.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ANT_CARE'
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

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ANT_CARE'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
    ENTITY zhimsiprescantenal ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_ant).
    LOOP AT  lt_ant INTO DATA(ls_ant).

      APPEND VALUE #(
    %tky = ls_ant-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print  = COND #( WHEN ls_ant-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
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

  METHOD print.
    TYPES: BEGIN OF st_rowtab,
             zdate    TYPE string,
             week     TYPE string,
             place    TYPE string,
             method   TYPE string,
             weight   TYPE string,
             sex      TYPE string,
             complain TYPE string,
             feeding  TYPE string,
             outcome  TYPE string,
           END OF st_rowtab.
    " """"""""""""""""""""""""""""""""" MK ensetu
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
    """'""" "" '''''''''''''''''''''''''
    TYPES: BEGIN OF st_breast,
             breast_text TYPE string,
           END OF st_breast,
           BEGIN OF st_breastval,
             breast_val TYPE string,
           END OF st_breastval,
           BEGIN OF st_row1,
             external_text TYPE string,
           END OF st_row1,
           BEGIN OF st_row2,
             external_value TYPE string,
           END OF st_row2,
           BEGIN OF st_row3,
             urethral_text TYPE string,
           END OF st_row3,
           BEGIN OF st_row4,
             urethral_value TYPE string,
           END OF st_row4,
           BEGIN OF st_row5,
             urethra_text TYPE string,
           END OF st_row5,
           BEGIN OF st_row6,
             urethra_value TYPE string,
           END OF st_row6,
           BEGIN OF st_row7,
             vagina_text TYPE string,
           END OF st_row7,
           BEGIN OF st_row8,
             vagina_value TYPE string,
           END OF st_row8,
           BEGIN OF st_row9,
             bladder_text TYPE string,
           END OF st_row9,
           BEGIN OF st_row10,
             bladder_value TYPE string,
           END OF st_row10,
           BEGIN OF st_row11,
             uterus_text TYPE string,
           END OF st_row11,
           BEGIN OF st_row12,
             uterus_value TYPE string,
           END OF st_row12,
           BEGIN OF st_row13,
             adnexa_text TYPE string,
           END OF st_row13,
           BEGIN OF st_row14,
             adnexa_value TYPE string,
           END OF st_row14,
           BEGIN OF st_row15,
             anus_text TYPE string,
           END OF st_row15,
           BEGIN OF st_row16,
             anus_value TYPE string,
           END OF st_row16,
           BEGIN OF st_row17,
             digital_text TYPE string,
           END OF st_row17,
           BEGIN OF st_row18,
             digital_value TYPE string,
           END OF st_row18.


    TYPES: BEGIN OF st_xml,

             opdbill        TYPE zpresc_nephro-opd_bill,
             uhid           TYPE  zpresc_nephro-patientid,
             patname        TYPE string,
             docname        TYPE zpresc_nephro-doctorname,
             billdate       TYPE zpresc_nephro-opddate,
             patage         TYPE string,
             gender         TYPE zpresc_nephro-gender,
             vistdate       TYPE zpresc_nephro-zdate,
             payername      TYPE zpresc_nephro-payername,
             chieftxt       TYPE zchif_comp1000,
             chiefvalue     TYPE zchif_comp1000,
             present_txt    TYPE zchif_comp1000,
             present_val    TYPE zchif_comp1000,
             allergy_txt    TYPE zchif_comp1000,
             allergy_val    TYPE zchif_comp1000,
             married_co     TYPE string,
             consg_y        TYPE string,
             consg_n        TYPE string,
             prev_cont      TYPE string,
             mens_hist      TYPE string,
             mens_reg       TYPE string,
             mens_irreg     TYPE string,
             lmp            TYPE string,
             edd            TYPE string,
             finaledd       TYPE string,

             hypothy        TYPE string,
             hyperthy       TYPE string,
             hyperten       TYPE string,
             diabetes       TYPE string,
             pet            TYPE string,
             anaemia        TYPE string,
             previous       TYPE string,
             gestational    TYPE string,
             rhincom        TYPE string,
             boh            TYPE string,
             obesity        TYPE string,
             twins          TYPE string,
             fetility       TYPE string,
             ptl            TYPE string,
             othrs          TYPE string,
             pain_y         TYPE string,
             pain_n         TYPE string,
             pain_scoretxt  TYPE string,
             pain_score     TYPE string,
             pain_m_n       TYPE string,
             pain_m_y       TYPE string,
             past_medi      TYPE string,
             family_hist    TYPE string,
             social_hist    TYPE string,
             current_medi   TYPE string,

             bp             TYPE string,
             temp           TYPE string,
             rr             TYPE string,
             pulse          TYPE string,
             rhythm         TYPE string,
             character      TYPE string,
             height         TYPE string,
             weight         TYPE string,
             bmi            TYPE string,
             phynote        TYPE string,
             appearance     TYPE string,
             prognosis      TYPE string,
             nutrition      TYPE string,

             mass_y         TYPE string,
             mass_n         TYPE string,
             hernia_y       TYPE string,
             hernia_n       TYPE string,
             organo_y       TYPE string,
             organo_n       TYPE string,
             scar_y         TYPE string,
             scar_n         TYPE string,
             others         TYPE string,
             pfdiagons      TYPE string,
             treat_invs     TYPE string,
             treat_main     TYPE string,
             host_stay      TYPE string,
             hr_yes         TYPE string,
             hr_no          TYPE string,
             remarks_val    TYPE zchif_comp1000,
             follow_dt      TYPE zdate,
             date           TYPE string,
             time           TYPE string,

             doc_name2      TYPE zchiefcomp,
             doc_deg        TYPE zchiefcomp,
             doc_reg_no     TYPE c LENGTH 60,

*             signature     TYPE string,
             signature      TYPE zattach,
             breast         TYPE STANDARD TABLE OF st_breast WITH EMPTY KEY,
             breastval      TYPE STANDARD TABLE OF st_breastval WITH EMPTY KEY,
             row1           TYPE STANDARD TABLE OF st_row1 WITH EMPTY KEY,
             row2           TYPE STANDARD TABLE OF st_row2 WITH EMPTY KEY,
             row3           TYPE STANDARD TABLE OF st_row3 WITH EMPTY KEY,
             row4           TYPE STANDARD TABLE OF st_row4 WITH EMPTY KEY,
             row5           TYPE STANDARD TABLE OF st_row5 WITH EMPTY KEY,
             row6           TYPE STANDARD TABLE OF st_row6 WITH EMPTY KEY,
             row7           TYPE STANDARD TABLE OF st_row7 WITH EMPTY KEY,
             row8           TYPE STANDARD TABLE OF st_row8 WITH EMPTY KEY,
             row9           TYPE STANDARD TABLE OF st_row9 WITH EMPTY KEY,
             row10          TYPE STANDARD TABLE OF st_row10 WITH EMPTY KEY,
             row11          TYPE STANDARD TABLE OF st_row11 WITH EMPTY KEY,
             row12          TYPE STANDARD TABLE OF st_row12 WITH EMPTY KEY,
             row13          TYPE STANDARD TABLE OF st_row13 WITH EMPTY KEY,
             row14          TYPE STANDARD TABLE OF st_row14 WITH EMPTY KEY,
             row15          TYPE STANDARD TABLE OF st_row15 WITH EMPTY KEY,
             row16          TYPE STANDARD TABLE OF st_row16 WITH EMPTY KEY,
             row17          TYPE STANDARD TABLE OF st_row17 WITH EMPTY KEY,
             row18          TYPE STANDARD TABLE OF st_row18 WITH EMPTY KEY,
             row_tab        TYPE STANDARD TABLE OF st_rowtab WITH EMPTY KEY,

             """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
             discharge_item TYPE STANDARD TABLE OF ty_medicine WITH NON-UNIQUE DEFAULT KEY,
             row_other      TYPE STANDARD TABLE OF ty_med_others WITH NON-UNIQUE DEFAULT KEY,
             """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

           END OF st_xml.

    DATA : lt_breast    TYPE TABLE OF st_breast,
           wa_breast    TYPE st_breast,
           lt_breastval TYPE TABLE OF st_breastval,
           wa_breastval TYPE st_breastval,
           lt_row1      TYPE TABLE OF st_row1,
           wa_row1      TYPE st_row1,
           lt_row2      TYPE TABLE OF st_row2,
           wa_row2      TYPE st_row2,
           lt_row3      TYPE TABLE OF st_row3,
           wa_row3      TYPE st_row3,
           lt_row4      TYPE TABLE OF st_row4,
           wa_row4      TYPE st_row4,
           lt_row5      TYPE TABLE OF st_row5,
           wa_row5      TYPE st_row5,
           lt_row6      TYPE TABLE OF st_row6,
           wa_row6      TYPE st_row6,
           lt_row7      TYPE TABLE OF st_row7,
           wa_row7      TYPE st_row7,
           lt_row8      TYPE TABLE OF st_row8,
           wa_row8      TYPE st_row8,
           lt_row9      TYPE TABLE OF st_row9,
           wa_row9      TYPE st_row9,
           lt_row10     TYPE TABLE OF st_row10,
           wa_row10     TYPE st_row10,
           lt_row11     TYPE TABLE OF st_row11,
           wa_row11     TYPE st_row11,
           lt_row12     TYPE TABLE OF st_row12,
           wa_row12     TYPE st_row12,
           lt_row13     TYPE TABLE OF st_row13,
           wa_row13     TYPE st_row13,
           lt_row14     TYPE TABLE OF st_row14,
           wa_row14     TYPE st_row14,
           lt_row15     TYPE TABLE OF st_row15,
           wa_row15     TYPE st_row15,
           lt_row16     TYPE TABLE OF st_row16,
           wa_row16     TYPE st_row16,
           lt_row17     TYPE TABLE OF st_row17,
           wa_row17     TYPE st_row17,
           lt_row18     TYPE TABLE OF st_row18,
           wa_row18     TYPE st_row18,
           lt_rowtab    TYPE TABLE OF st_rowtab,
           wa_rowtab    TYPE st_rowtab,
           """"""""""""""""""""""""""""""""""""""""""""" MK ensetu
           it_medicine  TYPE STANDARD TABLE OF ty_medicine,
           wa_medicine  TYPE ty_medicine,
           it_medoth    TYPE STANDARD TABLE OF ty_med_others,
           wa_medoth    TYPE ty_med_others.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""

    DATA : lt_xml TYPE STANDARD TABLE OF st_xml,
           wa_xml TYPE st_xml.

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

    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
    ENTITY zhimsiprescantenal
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_presc_antenal).

    """""""""""""""""""""""""""""""""""""""""""""""""" mk ensetu

    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
       ENTITY zhimsiprescantenal BY \_antenal ALL FIELDS WITH
       CORRESPONDING #( keys )
       RESULT DATA(it_antenal_med).

    """"""""""""""""""""""""""""""""""""""""""""""""""""""

    LOOP AT it_presc_antenal ASSIGNING FIELD-SYMBOL(<fs_presc_antenal_pdf>).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @<fs_presc_antenal_pdf>-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_presc_antenal_pdf>-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @<fs_presc_antenal_pdf>-opdbill AND doctorid = @<fs_presc_antenal_pdf>-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_presc_antenal_pdf>-patientid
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
      wa_xml-opdbill        = <fs_presc_antenal_pdf>-opdbill.
*      wa_xml-patname        = ls_payer-pat_name.
      wa_xml-docname        = ls_clinic-docname.
      wa_xml-billdate       = ls_payer-zdate.
      wa_xml-uhid           = <fs_presc_antenal_pdf>-patientid.
      wa_xml-gender         = ls_patreg-zgender.
      wa_xml-vistdate       = ls_clinic-book_date.
      wa_xml-payername      = ls_payer-payername.

      IF <fs_presc_antenal_pdf>-chiefcomp IS NOT INITIAL.
        wa_xml-chieftxt = 'Chief Complaint'.
        wa_xml-chiefvalue  = <fs_presc_antenal_pdf>-chiefcomp.
      ENDIF.
      IF <fs_presc_antenal_pdf>-histprstill IS NOT INITIAL.
        wa_xml-present_txt = 'History of Present Illness'.
        wa_xml-present_val  = <fs_presc_antenal_pdf>-histprstill.
      ENDIF.
      IF <fs_presc_antenal_pdf>-allergy IS NOT INITIAL.
        wa_xml-allergy_txt = 'Allergy Profile:'.
        wa_xml-allergy_val  = <fs_presc_antenal_pdf>-allergy.
      ENDIF.

      DATA docid TYPE zdoc_visit_id.
      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_antenal_pdf>-zcreatedby INTO @DATA(doc_detils).
      docid = doc_detils-doctorid.
      DATA(lv_doc_id) = |{ docid ALPHA = IN }|.
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doc_id
      INTO @DATA(ls_doctor).
      wa_xml-doc_deg    = ls_doctor-doctordegree.
      wa_xml-doc_reg_no = ls_doctor-doctorreg.
      wa_xml-doc_name2  = ls_doctor-doctorname.

      wa_xml-signature  = doc_detils-attachment.

      wa_xml-married_co   = <fs_presc_antenal_pdf>-marriedyears.
      IF <fs_presc_antenal_pdf>-consanguinity = 'YES'.
        wa_xml-consg_y    = '1'.
        wa_xml-consg_n = '0'.
      ELSEIF <fs_presc_antenal_pdf>-consanguinity = 'NO'.
        wa_xml-consg_y    = '0'.
        wa_xml-consg_n = '1'.
      ENDIF.

*      wa_xml-prev_cont = <fs_presc_antenal_pdf>-
      wa_xml-mens_hist = <fs_presc_antenal_pdf>-mensturalhist.
      IF <fs_presc_antenal_pdf>-mensturalreg = 'YES'.
        wa_xml-mens_reg  = '1'.
        wa_xml-mens_irreg = '0'.
      ELSEIF <fs_presc_antenal_pdf>-mensturalreg = 'NO'.
        wa_xml-mens_reg  = '0'.
        wa_xml-mens_irreg = '1'.
      ENDIF.

      wa_xml-lmp = <fs_presc_antenal_pdf>-lmp .
      wa_xml-edd = <fs_presc_antenal_pdf>-edd .
      wa_xml-finaledd = <fs_presc_antenal_pdf>-finaledd .


      IF <fs_presc_antenal_pdf>-hypothyroidism = 'YES'.
        wa_xml-hypothy = '1'.
      ELSEIF <fs_presc_antenal_pdf>-hypothyroidism = 'NO'.
        wa_xml-hypothy = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-hyperthyroidism = 'YES'.
        wa_xml-hyperthy = '1'.
      ELSEIF <fs_presc_antenal_pdf>-hyperthyroidism = 'NO'.
        wa_xml-hyperthy = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-hypertension = 'YES'.
        wa_xml-hyperten = '1'.
      ELSEIF <fs_presc_antenal_pdf>-hypertension = 'NO'.
        wa_xml-hyperten = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-diabetes = 'YES'.
        wa_xml-diabetes = '1'.
      ELSEIF <fs_presc_antenal_pdf>-diabetes = 'NO'.
        wa_xml-diabetes = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-pet = 'YES'.
        wa_xml-pet = '1'.
      ELSEIF <fs_presc_antenal_pdf>-pet = 'NO'.
        wa_xml-pet = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-anaemia = 'YES'.
        wa_xml-anaemia = '1'.
      ELSEIF <fs_presc_antenal_pdf>-anaemia = 'NO'.
        wa_xml-anaemia = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-prelscs = 'YES'.
        wa_xml-previous = '1'.
      ELSEIF <fs_presc_antenal_pdf>-prelscs = 'NO'.
        wa_xml-previous = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-gestationalhyper = 'YES'.
        wa_xml-gestational = '1'.
      ELSEIF <fs_presc_antenal_pdf>-gestationalhyper = 'NO'.
        wa_xml-gestational = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-rhincom = 'YES'.
        wa_xml-rhincom = '1'.
      ELSEIF <fs_presc_antenal_pdf>-rhincom = 'NO'.
        wa_xml-rhincom = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-boh = 'YES'.
        wa_xml-boh = '1'.
      ELSEIF <fs_presc_antenal_pdf>-boh = 'NO'.
        wa_xml-boh = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-obesity = 'YES'.
        wa_xml-obesity = '1'.
      ELSEIF <fs_presc_antenal_pdf>-obesity = 'NO'.
        wa_xml-obesity = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-twinsml = 'YES'.
        wa_xml-twins = '1'.
      ELSEIF <fs_presc_antenal_pdf>-twinsml = 'NO'.
        wa_xml-twins = '0'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-fertilitytrt = 'YES'.
        wa_xml-fetility = '1'.
      ELSEIF <fs_presc_antenal_pdf>-fertilitytrt = 'NO'.
        wa_xml-fetility = '0'.
      ENDIF.
      IF <fs_presc_antenal_pdf>-ptllabour = 'YES'.
        wa_xml-ptl = '1'.
      ELSEIF <fs_presc_antenal_pdf>-ptllabour = 'NO'.
        wa_xml-ptl = '0'.
      ENDIF.
      wa_xml-othrs = <fs_presc_antenal_pdf>-oth.

      IF <fs_presc_antenal_pdf>-painscrn = 'YES'.
        wa_xml-pain_n        = '0'.
        wa_xml-pain_y        = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_antenal_pdf>-painscore.
      ELSEIF  <fs_presc_antenal_pdf>-painscrn = 'NO'.
        wa_xml-pain_n        = '1'.
        wa_xml-pain_y        = '0'.
      ENDIF.
      IF <fs_presc_antenal_pdf>-painmanage = 'YES'.
        wa_xml-pain_m_n      = '0'.
        wa_xml-pain_m_y      = '1'.
      ELSEIF <fs_presc_antenal_pdf>-painmanage = 'NO'.
        wa_xml-pain_m_n      = '1'.
        wa_xml-pain_m_y      = '0'.
      ENDIF.

      wa_xml-past_medi = <fs_presc_antenal_pdf>-pastmedhist.
      wa_xml-family_hist = <fs_presc_antenal_pdf>-familyhist.
      wa_xml-social_hist = <fs_presc_antenal_pdf>-socialhist.
      wa_xml-current_medi = <fs_presc_antenal_pdf>-currmedi.
      wa_xml-bp           = <fs_presc_antenal_pdf>-phybp.
      wa_xml-temp         = <fs_presc_antenal_pdf>-phytemp.
      wa_xml-rr = <fs_presc_antenal_pdf>-phyresp.
      wa_xml-pulse = <fs_presc_antenal_pdf>-phypulse.
      wa_xml-rhythm = <fs_presc_antenal_pdf>-phyrhythm.
      wa_xml-character = <fs_presc_antenal_pdf>-phycharacter.
      wa_xml-height = <fs_presc_antenal_pdf>-phyheight.
      wa_xml-weight = <fs_presc_antenal_pdf>-phyweight.
      wa_xml-bmi = <fs_presc_antenal_pdf>-phybmi.
      wa_xml-phynote = <fs_presc_antenal_pdf>-phynote.

      wa_xml-appearance = <fs_presc_antenal_pdf>-genapper.
      wa_xml-prognosis = <fs_presc_antenal_pdf>-progonosis.
      wa_xml-nutrition = <fs_presc_antenal_pdf>-nutition.



      IF <fs_presc_antenal_pdf>-abdmass = 'YES'.
        wa_xml-mass_y = '1'.
        wa_xml-mass_n = '0'.
      ELSEIF <fs_presc_antenal_pdf>-abdmass = 'YES'.
        wa_xml-mass_y = '0'.
        wa_xml-mass_n = '1'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-abdhernia = 'YES'.
        wa_xml-hernia_y = '1'.
        wa_xml-hernia_n = '0'.
      ELSEIF <fs_presc_antenal_pdf>-abdhernia = 'NO'.
        wa_xml-hernia_y = '0'.
        wa_xml-hernia_n = '1'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-abdorgano = 'YES'.
        wa_xml-organo_y = '1'.
        wa_xml-organo_n = '0'.
      ELSEIF <fs_presc_antenal_pdf>-abdorgano = 'NO'.
        wa_xml-organo_y = '0'.
        wa_xml-organo_n = '1'.
      ENDIF.

      IF <fs_presc_antenal_pdf>-abdscar = 'YES'.
        wa_xml-scar_y = '1'.
        wa_xml-scar_n = '0'.
      ELSEIF <fs_presc_antenal_pdf>-abdscar = 'NO'.
        wa_xml-scar_y = '0'.
        wa_xml-scar_n = '1'.
      ENDIF.
      wa_xml-others = <fs_presc_antenal_pdf>-abdoth.


      wa_breast-breast_text = 'BREAST'.
      wa_breastval-breast_val = <fs_presc_antenal_pdf>-breast.
      wa_row1-external_text = 'EXTERNAL GENITALIA'.
      wa_row2-external_value = <fs_presc_antenal_pdf>-extgen.
      wa_row3-urethral_text = 'URETHRAL MEATUS'.
      wa_row4-urethral_value = <fs_presc_antenal_pdf>-urethralmeatus.
      wa_row5-urethra_text = 'URETHRA'.
      wa_row6-urethra_value = <fs_presc_antenal_pdf>-urethra.
      wa_row7-vagina_text = 'VAGINA'.
      wa_row8-vagina_value = <fs_presc_antenal_pdf>-prevaginal.
      wa_row9-bladder_text = 'BLADDER'.
      wa_row10-bladder_value = <fs_presc_antenal_pdf>-bladder.

      wa_row11-uterus_text = 'UTERUS'.
      wa_row12-uterus_value = <fs_presc_antenal_pdf>-uterus.
      wa_row13-adnexa_text = 'ADNEXA'.
      wa_row14-adnexa_value = <fs_presc_antenal_pdf>-presentation.
      wa_row15-anus_text = 'ANUS & PERINEUM'.
      wa_row16-anus_value = <fs_presc_antenal_pdf>-anus.
      wa_row17-digital_text = 'DIGITAL RECTAL EXAMINATION'.
      wa_row18-digital_value = <fs_presc_antenal_pdf>-digirectal.

      """""""""""""""""""""""""""""""""""""""""""""""""" mk ensetu
      SORT : it_antenal_med BY slno ASCENDING.
*      DATA(note_flag) = 1.
      LOOP AT it_antenal_med ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
        wa_medicine-medi   =       <fs_med_pdf>-medcinname.
        wa_medicine-route  =       <fs_med_pdf>-route .
        wa_medicine-dosage =      <fs_med_pdf>-dosage.
        wa_medicine-value  =       <fs_med_pdf>-value .
        wa_medicine-duration   =       <fs_med_pdf>-duration .
        wa_medicine-when   =       <fs_med_pdf>-zwhen .
        IF <fs_med_pdf>-note IS NOT INITIAL.
          wa_medoth-medi_other = <fs_med_pdf>-medcinname.
          wa_medoth-others = <fs_med_pdf>-note.

          APPEND wa_medoth TO it_medoth.
          CLEAR: wa_medoth.
        ENDIF.

        APPEND wa_medicine TO it_medicine.
        CLEAR: wa_medicine.
      ENDLOOP.

      APPEND wa_breast  TO  lt_breast.
      APPEND wa_breastval  TO  lt_breastval.
      APPEND wa_row1  TO  lt_row1.
      APPEND wa_row2  TO  lt_row2.
      APPEND wa_row3  TO  lt_row3.
      APPEND wa_row4  TO  lt_row4.
      APPEND wa_row5  TO  lt_row5.
      APPEND wa_row6  TO  lt_row6.
      APPEND wa_row7  TO  lt_row7.
      APPEND wa_row8  TO  lt_row8.
      APPEND wa_row9  TO  lt_row9.
      APPEND wa_row10 TO  lt_row10.
      APPEND wa_row11 TO  lt_row11.
      APPEND wa_row12 TO  lt_row12.
      APPEND wa_row13 TO  lt_row13.
      APPEND wa_row14 TO  lt_row14.
      APPEND wa_row15 TO  lt_row15.
      APPEND wa_row16 TO  lt_row16.
      APPEND wa_row17 TO  lt_row17.
      APPEND wa_row18 TO  lt_row18.



      wa_xml-pfdiagons = <fs_presc_antenal_pdf>-pfdiagnosis.
      wa_xml-treat_invs = <fs_presc_antenal_pdf>-treatinves.
      wa_xml-treat_main = <fs_presc_antenal_pdf>-treatmain.
      IF <fs_presc_antenal_pdf>-hosrequir = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-host_stay = <fs_presc_antenal_pdf>-hosstay.
      ELSEIF <fs_presc_antenal_pdf>-hosrequir = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.
      wa_xml-date = sys_date.
      wa_xml-time = systime_local.
      wa_xml-remarks_val = <fs_presc_antenal_pdf>-remarks.
      wa_xml-follow_dt = <fs_presc_antenal_pdf>-followdt.
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""


      SELECT  itemno,
      zdate,
       week ,
       place,
       method,
       weight,
       gernder,
       complication,
       feeding,
       outcome FROM zpresc_antenal_i WHERE opd_bill EQ @<fs_presc_antenal_pdf>-opdbill AND
       zuid EQ @<fs_presc_antenal_pdf>-zuid INTO TABLE @DATA(it_presc_antenal_i).
      IF it_presc_antenal_i IS NOT INITIAL.
        SORT it_presc_antenal_i BY itemno.
        LOOP AT it_presc_antenal_i  ASSIGNING FIELD-SYMBOL(<fs_presc_antenal_i>).
          wa_rowtab-zdate = <fs_presc_antenal_i>-zdate.
          wa_rowtab-week = <fs_presc_antenal_i>-week.
          wa_rowtab-place = <fs_presc_antenal_i>-place.
          wa_rowtab-method = <fs_presc_antenal_i>-method.
          wa_rowtab-weight = <fs_presc_antenal_i>-weight.
          wa_rowtab-sex = <fs_presc_antenal_i>-gernder.
          wa_rowtab-complain = <fs_presc_antenal_i>-complication.
          wa_rowtab-feeding = <fs_presc_antenal_i>-feeding.
          wa_rowtab-outcome = <fs_presc_antenal_i>-outcome.
          APPEND wa_rowtab  TO  lt_rowtab.
          CLEAR: wa_rowtab.
        ENDLOOP.

        MOVE-CORRESPONDING lt_rowtab    TO wa_xml-row_tab.
      ENDIF.


      MOVE-CORRESPONDING lt_breast     TO wa_xml-breast.
      MOVE-CORRESPONDING lt_breastval  TO wa_xml-breastval.
      MOVE-CORRESPONDING lt_row1       TO wa_xml-row1.
      MOVE-CORRESPONDING lt_row2       TO wa_xml-row2.
      MOVE-CORRESPONDING lt_row3       TO wa_xml-row3.
      MOVE-CORRESPONDING lt_row4       TO wa_xml-row4.
      MOVE-CORRESPONDING lt_row5       TO wa_xml-row5.
      MOVE-CORRESPONDING lt_row6       TO wa_xml-row6.
      MOVE-CORRESPONDING lt_row7       TO wa_xml-row7.
      MOVE-CORRESPONDING lt_row8       TO wa_xml-row8.
      MOVE-CORRESPONDING lt_row9       TO wa_xml-row9.
      MOVE-CORRESPONDING lt_row10      TO wa_xml-row10.
      MOVE-CORRESPONDING lt_row11      TO wa_xml-row11.
      MOVE-CORRESPONDING lt_row12      TO wa_xml-row12.
      MOVE-CORRESPONDING lt_row13      TO wa_xml-row13.
      MOVE-CORRESPONDING lt_row14      TO wa_xml-row14.
      MOVE-CORRESPONDING lt_row15      TO wa_xml-row15.
      MOVE-CORRESPONDING lt_row16      TO wa_xml-row16.
      MOVE-CORRESPONDING lt_row17      TO wa_xml-row17.
      MOVE-CORRESPONDING lt_row18      TO wa_xml-row18.
      MOVE-CORRESPONDING it_medicine   TO wa_xml-discharge_item.
      MOVE-CORRESPONDING it_medoth     TO wa_xml-row_other.



      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_doc_presc_antenatal SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
                                         THEN 'ZHIMS_DOC_ANTENATAL_CARE'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_ANTENATAL' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_ANTENATAL_CARE' ).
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
          cl_http_destination_provider=>create_by_url( lv_endpoint2 ).                        " Added by Ishani Jana
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_ANTENATAL_CARE/templates/ZHIMS_DOC_ANTENATAL_CARE' ).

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

      <fs_presc_antenal_pdf>-attachment = lv_pdf.
      <fs_presc_antenal_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_presc_antenal_pdf>-opdbill  '.PDF' INTO <fs_presc_antenal_pdf>-filename.


*      MODIFY it_presc_nephro FROM <fs_presc_nephro_pdf> TRANSPORTING attachment mimetype filename WHERE zuid EQ <fs_presc_nephro_pdf>-zuid.
*      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*      ENTITY ZhimsIPrescNephro
*      UPDATE FIELDS ( attachment mimetype filename  )
*      WITH CORRESPONDING #( it_presc_nephro )
*      REPORTED DATA(report_pdf)
*      FAILED DATA(failed_pdf).

      MODIFY ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
      ENTITY zhimsiprescantenal
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_presc_antenal )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
      ENTITY zhimsiprescantenal
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
   ENTITY zhimsiprescantenal ALL FIELDS WITH
   CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
      ENTITY zhimsiprescantenal
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phytemp phyresp phyheight phyweight phypulse phyrhythm phybmi phynote painscore painscrn )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      opddate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
                      doctorid         = ls_pat_detl-doctorid
                      age              = ls_pat_detl-age
                      ageunit         = ls_pat_detl-age_unit
                      payername        = ls_pat_detl-payername
                      phybp           =  ls_nur_detl-bodypres
                      phytemp         =  ls_nur_detl-bodytemp
                      phyresp         =  ls_nur_detl-resprate
*                      PhyCharacter = ls_nur_detl- // Need clarity
                      phyheight       =  ls_nur_detl-height
                      phyweight       =  ls_nur_detl-weight
                      phypulse        =  ls_nur_detl-pulse
                      phyrhythm       =  ls_nur_detl-resprate
                      phybmi          = ls_nur_detl-bmi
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
                      ageunit          = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
                      phybp            = if_abap_behv=>mk-on
                      phytemp          = if_abap_behv=>mk-on
                      phyresp          = if_abap_behv=>mk-on
                      phyheight        = if_abap_behv=>mk-on
                      phyweight        = if_abap_behv=>mk-on
                      phypulse         = if_abap_behv=>mk-on
                      phyrhythm        = if_abap_behv=>mk-on
                      phybmi           = if_abap_behv=>mk-on
                      phynote       = if_abap_behv=>mk-on
                      painscore    = if_abap_behv=>mk-on
                      painscrn     = if_abap_behv=>mk-on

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
    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
      ENTITY zhimsiprescantenal ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
      ENTITY zhimsiprescantenal
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_nurs IN it_nursing (
                                                %key = ls_nurs-%key
                                                %is_draft = ls_nurs-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD earlynumbering_cba_anitem.
    SELECT   opdbill AS opdbill, itemno AS item_no FROM zpresc_antenal_d
        FOR ALL ENTRIES IN @entities
        WHERE opdbill = @entities-opdbill
           INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       INTO @DATA(lv_slno1).

      SORT : ls_final_key-%target BY itemno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-opdbill = ls_final_key-opdbill.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_presc_antenal_i.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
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
  """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""  mk ensetu
  METHOD earlynumbering_cba_antenal.
    SELECT opdbill, slno, zuid FROM zpresc_ant_med_d
       FOR ALL ENTRIES IN @entities
       WHERE opdbill = @entities-opdbill
       AND zuid = @entities-zuid
        INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zpresc_anten_med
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
        ls_item-slno = lv_itemno.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_presc_antenal_m.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.

  """""""""""""""""""""""""""""  """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

  METHOD fetchdata.

    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
          ENTITY zhimsiprescantenal ALL FIELDS WITH
          CORRESPONDING #( keys ) RESULT DATA(it_antenal).

    LOOP AT it_antenal INTO DATA(wa_antenal).
      IF it_antenal[ 1 ]-predata = 'Yes'.

        SELECT patient_id FROM zopd_bill
                FOR ALL ENTRIES IN @keys
                  WHERE opd_bill = @keys-opdbill
                  INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zpresc_antenatal
                WHERE patientid  = @it_pat
                INTO TABLE @DATA(it_anten).

        SORT it_anten BY zcreatedat DESCENDING.

        READ TABLE it_anten INDEX 1 INTO DATA(ls_anten).

**-------------------------------*
        READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
               ENTITY zhimsiprescantenal BY \_antenal ALL FIELDS WITH
               CORRESPONDING #( keys )
               RESULT DATA(it_anten_med).

        SELECT * FROM zpresc_anten_med
                WHERE opd_bill = @ls_anten-opd_bill
                INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

        READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
          ENTITY zhimsiprescantenal BY \_anitem
          ALL FIELDS WITH CORRESPONDING #( keys )
          RESULT DATA(it_anten_i).

        SELECT * FROM zpresc_antenal_i
                WHERE opd_bill = @ls_anten-opd_bill
                INTO TABLE @DATA(it_item2).

        SORT it_item2 BY itemno ASCENDING.
**-------------------------------*
        MODIFY ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
                   ENTITY zhimsiprescantenal
                   UPDATE FIELDS ( chiefcomp
              histprstill
              marriedyears
              consanguinity
              mensturalhist
              mensturalreg
              lmp
              edd
              finaledd
              obstetrichist
              hypothyroidism
              hyperthyroidism
              hypertension
              diabetes
              pet
              anaemia
              rhincom
              prelscs
              gestationalhyper
              boh
              obesity
              twinsml
              fertilitytrt
              ptllabour
              oth
              painscrn
              painscore
              painmanage
              pastmedhist
              familyhist
              socialhist
              currmedi
              phybp
              phytemp
              phyresp
              phypulse
              phyrhythm
              phycharacter
              phyheight
              phyweight
              phybmi
              genapper
              abdmass
              abdhernia
              abdorgano
              abdscar
              abdoth
              breast
              extgen
              urethralmeatus
              urethra
              prevaginal
              bladder
              uterus
              presentation
              adntenderness
              adnmass
              anus
              digirectal
              pfdiagnosis
              treatinves
              hosrequir
              hosstay
              allergy
              remarks
              followdt
              treatmain )

        WITH VALUE #( ( %key      = wa_antenal-%key
                                   %is_draft = wa_antenal-%is_draft

              chiefcomp               = ls_anten-chief_comp
              histprstill             = ls_anten-hist_prst_ill
              marriedyears            = ls_anten-married_years
              consanguinity           = ls_anten-consanguinity
              mensturalhist           = ls_anten-menstural_hist
              mensturalreg            = ls_anten-menstural_reg
              lmp                     = ls_anten-lmp
              edd                     = ls_anten-edd
              finaledd                = ls_anten-final_edd
              obstetrichist           = ls_anten-obstetric_hist
              hypothyroidism          = ls_anten-hypothyroidism
              hyperthyroidism         = ls_anten-hyperthyroidism
              hypertension            = ls_anten-hypertension
              diabetes                = ls_anten-diabetes
              pet                     = ls_anten-pet
              anaemia                 = ls_anten-anaemia
              rhincom                 = ls_anten-rh_incom
              prelscs                 = ls_anten-pre_lscs
              gestationalhyper        = ls_anten-gestational_hyper
              boh                     = ls_anten-boh
              obesity                 = ls_anten-obesity
              twinsml                 = ls_anten-twins_ml
              fertilitytrt            = ls_anten-fertility_trt
              ptllabour               = ls_anten-ptl_labour
              oth                     = ls_anten-oth
              painscrn                = ls_anten-pain_scrn
              painscore               = ls_anten-pain_score
              painmanage              = ls_anten-pain_manage
              pastmedhist             = ls_anten-past_med_hist
              familyhist              = ls_anten-family_hist
              socialhist              = ls_anten-social_hist
              currmedi                = ls_anten-curr_medi
              phybp                   = ls_anten-phy_bp
              phytemp                 = ls_anten-phy_temp
              phyresp                 = ls_anten-phy_resp
              phypulse                = ls_anten-phy_pulse
              phyrhythm               = ls_anten-phy_rhythm
              phycharacter            = ls_anten-phy_character
              phyheight               = ls_anten-phy_height
              phyweight               = ls_anten-phy_weight
              phybmi                  = ls_anten-phy_bmi
              genapper                = ls_anten-gen_apper
              abdmass                 = ls_anten-abd_mass
              abdhernia               = ls_anten-abd_hernia
              abdorgano               = ls_anten-abd_organo
              abdscar                 = ls_anten-abd_scar
              abdoth                  = ls_anten-abd_oth
              breast                  = ls_anten-breast
              extgen                  = ls_anten-ext_gen
              urethralmeatus          = ls_anten-urethral_meatus
              urethra                 = ls_anten-urethra
              prevaginal              = ls_anten-pre_vaginal
              bladder                 = ls_anten-bladder
              uterus                  = ls_anten-uterus
              presentation            = ls_anten-presentation
              adntenderness           = ls_anten-adn_tenderness
              adnmass                 = ls_anten-adn_mass
              anus                    = ls_anten-anus
              digirectal              = ls_anten-digi_rectal
              pfdiagnosis             = ls_anten-pf_diagnosis
              treatinves              = ls_anten-treat_inves
              hosrequir               = ls_anten-hos_requir
              hosstay                 = ls_anten-hos_stay
              allergy                 = ls_anten-allergy
              remarks                 = ls_anten-remarks
              followdt                = ls_anten-followdt
              treatmain               = ls_anten-treat_main

               %control  = VALUE #(


              chiefcomp               = if_abap_behv=>mk-on
              histprstill             = if_abap_behv=>mk-on
              marriedyears            = if_abap_behv=>mk-on
              consanguinity           = if_abap_behv=>mk-on
              mensturalhist           = if_abap_behv=>mk-on
              mensturalreg            = if_abap_behv=>mk-on
              lmp                     = if_abap_behv=>mk-on
              edd                     = if_abap_behv=>mk-on
              finaledd                = if_abap_behv=>mk-on
              obstetrichist           = if_abap_behv=>mk-on
              hypothyroidism          = if_abap_behv=>mk-on
              hyperthyroidism         = if_abap_behv=>mk-on
              hypertension            = if_abap_behv=>mk-on
              diabetes                = if_abap_behv=>mk-on
              pet                     = if_abap_behv=>mk-on
              anaemia                 = if_abap_behv=>mk-on
              rhincom                 = if_abap_behv=>mk-on
              prelscs                 = if_abap_behv=>mk-on
              gestationalhyper        = if_abap_behv=>mk-on
              boh                     = if_abap_behv=>mk-on
              obesity                 = if_abap_behv=>mk-on
              twinsml                 = if_abap_behv=>mk-on
              fertilitytrt            = if_abap_behv=>mk-on
              ptllabour               = if_abap_behv=>mk-on
              oth                     = if_abap_behv=>mk-on
              painscrn                = if_abap_behv=>mk-on
              painscore               = if_abap_behv=>mk-on
              painmanage              = if_abap_behv=>mk-on
              pastmedhist             = if_abap_behv=>mk-on
              familyhist              = if_abap_behv=>mk-on
              socialhist              = if_abap_behv=>mk-on
              currmedi                = if_abap_behv=>mk-on
              phybp                   = if_abap_behv=>mk-on
              phytemp                 = if_abap_behv=>mk-on
              phyresp                 = if_abap_behv=>mk-on
              phypulse                = if_abap_behv=>mk-on
              phyrhythm               =  if_abap_behv=>mk-on
              phycharacter            = if_abap_behv=>mk-on
              phyheight               = if_abap_behv=>mk-on
              phyweight               = if_abap_behv=>mk-on
              phybmi                  = if_abap_behv=>mk-on
              genapper                = if_abap_behv=>mk-on
              abdmass                 = if_abap_behv=>mk-on
              abdhernia               = if_abap_behv=>mk-on
              abdorgano               = if_abap_behv=>mk-on
              abdscar                 = if_abap_behv=>mk-on
              abdoth                  = if_abap_behv=>mk-on
              breast                  = if_abap_behv=>mk-on
              extgen                  = if_abap_behv=>mk-on
              urethralmeatus          = if_abap_behv=>mk-on
              urethra                 = if_abap_behv=>mk-on
              prevaginal              = if_abap_behv=>mk-on
              bladder                 = if_abap_behv=>mk-on
              uterus                  = if_abap_behv=>mk-on
              presentation            = if_abap_behv=>mk-on
              adntenderness           = if_abap_behv=>mk-on
              adnmass                 = if_abap_behv=>mk-on
              anus                    = if_abap_behv=>mk-on
              digirectal              = if_abap_behv=>mk-on
              pfdiagnosis             = if_abap_behv=>mk-on
              treatinves              = if_abap_behv=>mk-on
              hosrequir               = if_abap_behv=>mk-on
              hosstay                 = if_abap_behv=>mk-on
              allergy                 = if_abap_behv=>mk-on
              remarks                 = if_abap_behv=>mk-on
              followdt                = if_abap_behv=>mk-on
              treatmain               = if_abap_behv=>mk-on

                                    ) ) ).


        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE it_anten_med INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-predata    = 'Yes'.
          ls_child-zuid       = wa_antenal-zuid.
          ls_child-opdbill   = wa_antenal-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          APPEND ls_child TO it_anten_med.

          CLEAR: ls_child,ls_item.
        ENDLOOP.

        MODIFY ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
          ENTITY zhimsiprescantenal
            CREATE BY \_antenal
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN it_anten_med
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_antenal-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        predata    = ls_c-predata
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
              ).
        LOOP AT it_item2 INTO DATA(ls_item2).
          READ TABLE it_anten_i INTO DATA(ls_child2) WITH KEY opdbill = ls_item2-opd_bill.

          ls_child2-%is_draft    = '01'.
          ls_child2-predata      = 'Yes'.
          ls_child2-zuid         = wa_antenal-zuid.
          ls_child2-opdbill      = wa_antenal-opdbill.
          ls_child2-itemno       = ls_item2-itemno.
          ls_child2-zdate        = ls_item2-zdate.
          ls_child2-week         = ls_item2-week.
          ls_child2-place        = ls_item2-place.
          ls_child2-method       = ls_item2-method.
          ls_child2-weight       = ls_item2-weight.
          ls_child2-gernder      = ls_item2-gernder.
          ls_child2-complication = ls_item2-complication.
          ls_child2-feeding      = ls_item2-feeding.
          ls_child2-outcome    = ls_item2-outcome.
          APPEND ls_child2 TO it_anten_i.

          CLEAR: ls_child2,ls_item2.
        ENDLOOP.
        MODIFY ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
          ENTITY zhimsiprescantenal
            CREATE BY \_anitem
              AUTO FILL CID
              FIELDS ( zdate week place method weight gernder complication feeding outcome )
              WITH VALUE #(
                FOR ls_c2 IN it_anten_i
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_antenal-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        predata      = ls_c2-predata
                        zdate        = ls_c2-zdate
                        week         = ls_c2-week
                        place        = ls_c2-place
                        method       = ls_c2-method
                        weight       = ls_c2-weight
                        gernder      = ls_c2-gernder
                        complication = ls_c2-complication
                        feeding      = ls_c2-feeding
                        outcome      = ls_c2-outcome
                        %control = VALUE #(
                          zdate        = if_abap_behv=>mk-on
                          week         = if_abap_behv=>mk-on
                          place        = if_abap_behv=>mk-on
                          method       = if_abap_behv=>mk-on
                          weight       = if_abap_behv=>mk-on
                          gernder      = if_abap_behv=>mk-on
                          complication = if_abap_behv=>mk-on
                          feeding      = if_abap_behv=>mk-on
                          outcome      = if_abap_behv=>mk-on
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
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_antenal.
    DATA reported_patient LIKE LINE OF reported-zhimsiprescantenal.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_presc_antenal IN LOCAL MODE
    ENTITY zhimsiprescantenal
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_antenal
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid    ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhimsiprescantenal.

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

          APPEND reported_patient  TO reported-zhimsiprescantenal.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
