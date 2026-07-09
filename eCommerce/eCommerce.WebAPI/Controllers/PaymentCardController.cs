using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;

namespace eCommerce.WebAPI.Controllers
{
    public class PaymentCardController : BaseCRUDController<PaymentCardResponse, PaymentCardSearchObject, PaymentCardUpsertRequest, PaymentCardUpsertRequest, IPaymentCardService>
    {
        public PaymentCardController(IPaymentCardService paymentService) : base(paymentService)
        {
        }
    }
}
