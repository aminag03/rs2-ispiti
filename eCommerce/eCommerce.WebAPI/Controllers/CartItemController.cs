using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;
using Microsoft.AspNetCore.Mvc;

namespace eCommerce.WebAPI.Controllers
{
    public class CartItemController : BaseCRUDController<CartItemResponse, CartItemSearchObject, CartItemUpsertRequest, CartItemUpsertRequest, ICartItemService>
    {
        public CartItemController(ICartItemService cartItemService) : base(cartItemService)
        {
        }
    }
}
