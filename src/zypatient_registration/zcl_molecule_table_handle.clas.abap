CLASS zcl_molecule_table_handle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MOLECULE_TABLE_HANDLE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lt_molecule TYPE TABLE OF zphar_mole_group.
    DATA: lv_flag TYPE c LENGTH 1.

    IF lv_flag = 'X'.
      IF  lt_molecule IS NOT INITIAL.
        SELECT * FROM zphar_mole_group
        FOR ALL ENTRIES IN @lt_molecule
        WHERE matnr = @lt_molecule-matnr
        AND sfmolecule = @lt_molecule-sfmolecule
        INTO TABLE @DATA(lt_molecule_del).
        DELETE zphar_mole_group FROM TABLE @lt_molecule_del.
      ENDIF.
    ELSE.
      SELECT * FROM zphar_mole_group
        INTO TABLE @DATA(lt_molecule_del2).
      DELETE zphar_mole_group FROM TABLE @lt_molecule_del2.
    ENDIF..
  ENDMETHOD.
ENDCLASS.
