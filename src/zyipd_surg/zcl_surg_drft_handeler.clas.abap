CLASS zcl_surg_drft_handeler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SURG_DRFT_HANDELER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT * FROM zipd_surg_hdr_dt INTO TABLE @DATA(lt_surg_drft).
    DELETE zipd_surg_hdr_dt FROM TABLE @lt_surg_drft.

    SELECT * FROM zipd_sur_drug_dt INTO TABLE @DATA(lt_drug_drft).
    DELETE zipd_sur_drug_dt FROM TABLE @lt_drug_drft.

    SELECT * FROM zipd_sur_mate_dt INTO TABLE @DATA(lt_mate_drft).
    DELETE zipd_sur_mate_dt FROM TABLE @lt_mate_drft.

    SELECT * FROM zipd_surg_pro_dt INTO TABLE @DATA(lt_pro_drft).
    DELETE zipd_surg_pro_dt FROM TABLE @lt_pro_drft.

    SELECT * FROM zipd_sur_role_dt INTO TABLE @DATA(lt_role_drft).
    DELETE zipd_sur_role_dt FROM TABLE @lt_role_drft.

  ENDMETHOD.
ENDCLASS.
