using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;
using Microsoft.AspNetCore.Mvc;

namespace eCommerce.WebAPI.Controllers
{
    public class CartController : 
        BaseCRUDController<CartResponse, CartSearchObject, CartUpsertRequest, CartUpsertRequest, ICartService>
    {
        public CartController(ICartService cartService) : base(cartService)
        {
        }

        [HttpGet("User")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        public async Task<ActionResult<CartResponse>> GetByUserId([FromQuery] int userId)
        {
            var result = await _service.GetByUserId(userId);
            return Ok(result);
        }
    }
}
