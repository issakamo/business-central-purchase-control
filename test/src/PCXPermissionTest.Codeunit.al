namespace PurchaseControl.Purchasing.Test;

using Microsoft.Purchases.Document;
using PurchaseControl.Purchasing;
using System.TestLibraries.Utilities;

codeunit 51153 "PCX Permission Test"
{
    Subtype = Test;
    // NonRestrictive runs each test as 'D365 Full Access': full standard
    // Business Central access, but no Purchase Control permission set.
    // That is an ordinary purchasing user, which is what these tests check.
    TestPermissions = NonRestrictive;

    [Test]
    procedure PostReceipt_UserWithoutPurchaseControlPermissions_StillAssessesRisk()
    var
        PurchaseHeader: Record "Purchase Header";
        TestLibrary: Codeunit "PCX Purchase Test Library";
    begin
        // [GIVEN] A user with standard purchasing access but no Purchase Control permission set
        // [WHEN] They post a partial receipt (80 of 100), which also releases the order
        TestLibrary.CreatePurchaseOrderWithReceipt(100, 80, PurchaseHeader);

        // [THEN] Posting succeeds, and the risk engine still ran and flagged the shortfall
        PurchaseHeader.Get(PurchaseHeader."Document Type", PurchaseHeader."No.");
        Assert.AreEqual(
            Enum::"PCX Match Status"::"Quantity Mismatch",
            PurchaseHeader."PCX Current Match Status",
            'The risk assessment should run for users without a Purchase Control permission set');
    end;

    var
        Assert: Codeunit "Library Assert";
}
