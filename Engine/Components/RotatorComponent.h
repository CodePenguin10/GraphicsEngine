#pragma once
#include "Component.h"

namespace nu
{
	class RotatorComponent : public Component
	{
	public:
		CLASS_PROTOTYPE(RotatorComponent)

		void Update(float dt) override;
		void Read(const json::value_t& value) override;

		void UpdateGui() override;

	private:
		glm::vec3 m_rotation{ 0.0f };
	};
}