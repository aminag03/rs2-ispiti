using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;
using Microsoft.AspNetCore.Mvc;

namespace eCommerce.WebAPI.Controllers
{
    public class FavoriteController : BaseCRUDController<FavoriteResponse, FavoriteSearchObject, FavoriteUpsertRequest, FavoriteUpsertRequest, IFavoriteService>
    {
        public FavoriteController(IFavoriteService favoriteService) : base(favoriteService)
        {
        }

        [HttpGet("UserProductFavorite")]
        [Produces("application/json")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<ActionResult<FavoriteResponse>> GetWithMaxName([FromQuery] int userId, int productId)
        {
            var result = await _service.GetFirstUserProductFavorite(userId, productId);
            return Ok(result);
        }
    }
}
