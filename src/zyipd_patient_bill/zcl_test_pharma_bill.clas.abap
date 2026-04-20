CLASS zcl_test_pharma_bill DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TEST_PHARMA_BILL IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    SELECT * FROM zpatbh_pharma
    WHERE consumflag IS INITIAL
    INTO TABLE @DATA(lt_zpatbh_pharma_add).

    SELECT * FROM zpatbh_pharma

    INTO TABLE @DATA(lt_zpatbh_pharma_all).

    DELETE zpatbh_pharma FROM TABLE @lt_zpatbh_pharma_all.
    MODIFY zpatbh_pharma FROM TABLE @lt_zpatbh_pharma_add.
  ENDMETHOD.
ENDCLASS.
