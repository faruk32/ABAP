CLASS zcl_molecule_grp_hanldle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MOLECULE_GRP_HANLDLE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT * FROM zphar_mole_group
    INTO TABLE @DATA(lt_zphar_mole_group).
    DELETE zphar_mole_group FROM TABLE @lt_zphar_mole_group.
    COMMIT WORK.
  ENDMETHOD.
ENDCLASS.
